"""Build the pinned Git library dex and compile the Apktool project bridge."""
from argparse import ArgumentParser
from hashlib import sha256
import json
from pathlib import Path, PurePosixPath
from os import pathsep
import re
from shutil import copyfile
import subprocess
import sys
from tempfile import TemporaryDirectory
from urllib.request import urlopen
from zipfile import ZipFile

project = Path(__file__).resolve().parent
root = project.parents[1]
parser = ArgumentParser(description=__doc__)
parser.add_argument("android", type=Path)
parser.add_argument("r8", type=Path)
parser.add_argument("apktool", type=Path)
parser.add_argument("--cache", type=Path, default=root / ".local/git097")
parser.add_argument("--java-bin", type=Path)
args = parser.parse_args()
args.cache.mkdir(parents=True, exist_ok=True)

dependencies = []
git_sources = None
for entry in json.loads((project / "git-dependencies.json").read_text(encoding="utf-8")):
    target = args.cache / entry["file"]
    if not target.exists():
        with urlopen(entry["url"], timeout=45) as response:
            body = response.read()
        if sha256(body).hexdigest() != entry["sha256"]:
            raise SystemExit(f"Dependency integrity check failed for {target.name}")
        target.write_bytes(body)
    if sha256(target.read_bytes()).hexdigest() != entry["sha256"]:
        raise SystemExit(f"Dependency integrity check failed for {target.name}")
    if entry.get("sources"):
        git_sources = target.resolve()
    else:
        dependencies.append(target.resolve())

java = str(args.java_bin / "java") if args.java_bin else "java"
javac = str(args.java_bin / "javac") if args.java_bin else "javac"
options = [flag for dependency in dependencies for flag in ("--dependency", dependency)]
if args.java_bin:
    options += ["--java-bin", args.java_bin]

with TemporaryDirectory(prefix="xinjian-git-dex-") as directory:
    scratch = Path(directory)
    compatible = scratch / "jgit-android.jar"
    compiled = scratch / "compat"
    compiled.mkdir()
    patch_sources = [project / "android/org/eclipse/jgit/util/AndroidStreams.java"]
    selected = ("util/IO", "dircache/DirCacheCheckout", "internal/storage/file/PackObjectSizeIndexLoader",
                "internal/storage/file/PackObjectSizeIndexV1", "util/StringUtils", "storage/file/UserConfigFile",
                "treewalk/filter/ChangedPathTreeFilter", "internal/storage/file/GC", "transport/FetchProcess",
                "transport/BasePackFetchConnection", "transport/BundleFetchConnection",
                "internal/storage/file/RefDirectory", "internal/storage/file/PackDirectory", "util/io/ByteBufferInputStream")
    helper = "org.eclipse.jgit.util.AndroidStreams"
    with ZipFile(git_sources) as sources:
        for name in selected:
            entry = f"org/eclipse/jgit/{name}.java"
            source = sources.read(entry).decode("utf-8")
            patched = re.sub(r"\b(\w+)\.readNBytes\(", rf"{helper}.read(\1, ", source)
            patched = re.sub(r"\b(\w+)\.readAllBytes\(\)", rf"{helper}.read(\1, Integer.MAX_VALUE)", patched)
            patched = re.sub(r"\b(\w+)\.transferTo\(channel\)", rf"{helper}.transfer(\1, channel)", patched)
            patched = patched.replace("value.strip()", helper + ".strip(value)")
            patched = patched.replace("toText().strip()", helper + ".strip(toText())")
            patched = patched.replace("s.isBlank()", helper + ".strip(s).isEmpty()")
            patched = patched.replace("ProcessHandle.current().pid()", "android.os.Process.myPid()")
            patched = patched.replace("Objects.checkFromIndexSize(off, len, b.length)", helper + ".checkRange(off, len, b.length)")
            patched = patched.replace("Collectors.toUnmodifiableList()",
                "Collectors.collectingAndThen(Collectors.toList(), java.util.Collections::unmodifiableList)")
            patched = patched.replace("Collectors.toUnmodifiableSet()",
                "Collectors.collectingAndThen(Collectors.toSet(), java.util.Collections::unmodifiableSet)")
            if name == "transport/FetchProcess":
                # A shallow fetch must run on the first pass, then check its resulting
                # object graph against the shallow boundary installed by the transport.
                patched = patched.replace("!askForIsComplete()", "!askForIsComplete(false)")
                patched = patched.replace("!conn.didFetchTestConnectivity() && !askForIsComplete(false)",
                                          "!conn.didFetchTestConnectivity() && !askForIsComplete(true)")
                patched = patched.replace("askForIsComplete() throws", "askForIsComplete(boolean afterFetch) throws")
                patched = patched.replace("return transport.getDepth() == null;",
                                          "return afterFetch || transport.getDepth() == null;")
            if name in ("transport/BasePackFetchConnection", "transport/BundleFetchConnection"):
                patched = re.sub(r"ins\.newPackParser\((input|bin)\)", rf"ins.newPackParser({helper}.bounded(\1))", patched)
                patched = patched.replace("parser.setObjectChecker(transport.getObjectChecker());",
                    "parser.setObjectChecker(transport.getObjectChecker());\n\t\t\tparser.setMaxObjectSizeLimit(32L << 20);")
            if patched == source:
                raise SystemExit(f"No Android adaptations found in {entry}")
            target = scratch / "sources" / entry
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text(patched, encoding="utf-8")
            patch_sources.append(target)
    subprocess.run([javac, "--release", "17", "-encoding", "UTF-8", "-cp",
                    pathsep.join(str(item) for item in [args.android.resolve(), *dependencies]),
                    "-d", str(compiled), *map(str, patch_sources)], check=True)
    changed = {item.relative_to(compiled).as_posix(): item for item in compiled.rglob("*.class")}
    with ZipFile(dependencies[0]) as upstream, ZipFile(compatible, "w") as archive:
        for entry in upstream.infolist():
            if entry.filename not in changed:
                archive.writestr(entry, upstream.read(entry))
        for name, item in changed.items():
            archive.write(item, name)
    subprocess.run([java, "-cp", str(args.r8.resolve()), "com.android.tools.r8.D8", "--min-api", "21",
                    "--lib", str(args.android.resolve()), "--output", str(scratch),
                    str(compatible), *map(str, dependencies[1:])], check=True)
    if sorted(path.name for path in scratch.glob("*.dex")) != ["classes.dex"]:
        raise SystemExit("Git library must fit into a single secondary dex")
    subprocess.run([sys.executable, str(root / "native/lan/build.py"), args.android, args.r8,
                    args.apktool, "--component", "projects", *options], check=True)
    copyfile(scratch / "classes.dex", root / "modified/classes2.dex")

with ZipFile(dependencies[0]) as archive:
    for entry in archive.namelist():
        path = PurePosixPath(entry)
        if entry.startswith("org/eclipse/jgit/") and entry.endswith(".properties") and ".." not in path.parts:
            resource = root / "modified/unknown" / entry
            resource.parent.mkdir(parents=True, exist_ok=True)
            resource.write_bytes(archive.read(entry))
