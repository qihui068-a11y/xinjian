"""Offline ECJ/ART feasibility test. All input sources are fixed fixtures."""
import argparse
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
from time import perf_counter
from uuid import uuid4
from zipfile import ZipFile

parser = argparse.ArgumentParser()
parser.add_argument("--adb", required=True)
parser.add_argument("--port", default="5049")
parser.add_argument("--serial", required=True)
parser.add_argument("--android-jar", required=True, type=Path)
parser.add_argument("--r8", required=True, type=Path)
parser.add_argument("--ecj", required=True, type=Path)
args = parser.parse_args()
remote = "/data/local/tmp/xj-java-probe-" + uuid4().hex


def invoke(*command, check=True):
    return subprocess.run([str(arg) for arg in command], check=check, capture_output=True,
                          text=True, encoding="utf-8", timeout=50)


def adb(*command, check=True):
    return invoke(args.adb, "-P", args.port, "-s", args.serial, *command, check=check)


def dex(source, output):
    invoke("java", "-cp", args.r8, "com.android.tools.r8.D8", "--lib", args.android_jar,
           "--min-api", "30", "--output", output, source)


with TemporaryDirectory(prefix="xj-java-prototype-") as workdir:
    root = Path(workdir)
    (root / "Main.java").write_text('''package app;
public class Main {
  public static void main(String[] args) {
    java.util.List<Integer> xs = java.util.Arrays.asList(new A().sum(3));
    System.out.println("你好，信笺");
    System.out.println(xs.get(0));
  }
}
''', encoding="utf-8")
    (root / "A.java").write_text("package app; class A { int sum(int n) { return n + 1; } }", encoding="utf-8")
    (root / "Broken.java").write_text("package app; public class Wrong {}", encoding="utf-8")
    compiler = root / "compiler.jar"
    dex(args.ecj, compiler)
    with ZipFile(args.ecj) as source, ZipFile(compiler,"a") as target:
        for name in source.namelist():
            if not name.endswith((".class","/")) and not name.startswith("META-INF/"):
                target.writestr(name,source.read(name))
    adb("shell", "mkdir", "-p", remote + "/classes")
    try:
        uploaded = ["compiler.jar", "android.jar", "Main.java", "A.java", "Broken.java", "app.jar"]
        for local, name in [(compiler,"compiler.jar"),(args.android_jar,"android.jar")] + [
            (root / name,name) for name in ("Main.java","A.java","Broken.java")
        ]:
            adb("push",local,remote + "/" + name)
        base = ["shell","dalvikvm","-cp",remote + "/compiler.jar","org.eclipse.jdt.internal.compiler.batch.Main",
                "-proc:none","-encoding","UTF-8","-source","1.8","-target","1.8",
                "-bootclasspath",remote + "/android.jar","-d",remote + "/classes"]
        start = perf_counter()
        result = adb(*base,remote + "/Main.java",remote + "/A.java",check=False)
        print("Android ECJ compile",result.returncode,round(perf_counter()-start,3),result.stdout + result.stderr)
        result.check_returncode()
        failure = adb(*base,remote + "/Broken.java",check=False)
        assert failure.returncode != 0 and "Wrong" in failure.stderr
        print("Android ECJ compiler diagnostic",failure.stderr.strip())
        adb("pull",remote + "/classes/app",root)
        classes = root / "classes.jar"
        with ZipFile(classes,"w") as archive:
            for name in ("Main.class","A.class"):
                archive.write(root / "app" / name,"app/" + name)
        executable = root / "app.jar"
        dex(classes,executable)
        adb("push",executable,remote + "/app.jar")
        start = perf_counter()
        result = adb("shell","dalvikvm","-cp",remote + "/app.jar","app.Main")
        assert result.stdout.splitlines() == ["你好，信笺","4"]
        print("Android ART",result.returncode,round(perf_counter()-start,3),result.stdout.strip())
        print("ECJ jar bytes",args.ecj.stat().st_size,"compiler dex jar bytes",compiler.stat().st_size)
    finally:
        adb("shell","rm","-f",*[remote + "/" + name for name in uploaded],
            remote + "/classes/app/Main.class",remote + "/classes/app/A.class",check=False)
        adb("shell","rmdir",remote + "/classes/app",remote + "/classes",remote,check=False)
