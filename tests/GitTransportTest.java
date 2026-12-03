import org.eclipse.jgit.api.Git;
import org.eclipse.jgit.api.MergeCommand;
import org.eclipse.jgit.api.MergeResult;
import org.eclipse.jgit.lib.PersonIdent;
import org.eclipse.jgit.transport.RefSpec;
import org.eclipse.jgit.transport.RemoteRefUpdate;
import org.eclipse.jgit.transport.URIish;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.LinkOption;
import java.nio.file.Path;
import java.util.Comparator;

/** Real JGit push/fetch plus a standard Git clone against an isolated local bare remote. */
class GitTransportTest {
    private static final String BRANCH = "refs/heads/main";
    private static final PersonIdent TEST = new PersonIdent("XinJian fixture", "fixture@example.invalid");

    public static void main(String[] args) throws Exception {
        Path parent = Path.of(args[0]).toRealPath(LinkOption.NOFOLLOW_LINKS);
        Path temporary = Files.createTempDirectory(parent, "git-transport-");
        try {
            Path remote = temporary.resolve("remote.git");
            Path source = temporary.resolve("source");
            Path checkout = temporary.resolve("standard");
            command(temporary, "init", "--bare", "-b", "main", remote.toString());
            try (Git jgit = Git.init().setInitialBranch("main").setDirectory(source.toFile()).call()) {
                jgit.remoteAdd().setName("origin").setUri(new URIish(remote.toUri().toASCIIString())).call();
                String first = commit(jgit, source, "JGit first\n");
                expect(push(jgit) == RemoteRefUpdate.Status.OK, "initial push");
                command(temporary, "clone", "--branch", "main", remote.toString(), checkout.toString());
                expect(first.equals(command(checkout, "rev-parse", "HEAD")), "desktop Git reads JGit commit");
                Files.writeString(checkout.resolve("sample.txt"), "Desktop change\n");
                command(checkout, "add", "--", "sample.txt");
                command(checkout, "-c", "user.name=Fixture", "-c", "user.email=fixture@example.invalid", "commit", "-m", "Desktop update");
                command(checkout, "push", "origin", "main");
                jgit.fetch().setRemote("origin").setTransportConfigCallback(transport -> transport.setCheckFetchedObjects(true)).call();
                MergeResult status = jgit.merge().include(jgit.getRepository().exactRef("refs/remotes/origin/main"))
                        .setFastForward(MergeCommand.FastForwardMode.FF_ONLY).setCommit(false).call();
                expect(status.getMergeStatus() == MergeResult.MergeStatus.FAST_FORWARD, "fast-forward pull");
                expect("Desktop change".equals(Files.readString(source.resolve("sample.txt")).trim()), "pulled bytes");
                commit(jgit, source, "Divergent local change\n");
                Files.writeString(checkout.resolve("sample.txt"), "Another desktop change\n");
                command(checkout, "add", "--", "sample.txt");
                command(checkout, "-c", "user.name=Fixture", "-c", "user.email=fixture@example.invalid", "commit", "-m", "Own second update");
                command(checkout, "push", "origin", "main");
                expect(push(jgit) == RemoteRefUpdate.Status.REJECTED_NONFASTFORWARD, "non-fast-forward rejection");
            }
            System.out.println("PASS local bare Git remote: push, desktop Git reads commit, fetch, fast-forward and non-fast-forward refusal");
        } finally {
            Path checked = temporary.toRealPath(LinkOption.NOFOLLOW_LINKS);
            if (checked.getParent().equals(parent) && checked.getFileName().toString().startsWith("git-transport-")) {
                try (var files = Files.walk(checked)) {
                    for (Path path : files.sorted(Comparator.reverseOrder()).toList()) {
                        if (Files.isRegularFile(path, LinkOption.NOFOLLOW_LINKS)) path.toFile().setWritable(true);
                        Files.deleteIfExists(path);
                    }
                }
            }
        }
    }

    private static String commit(Git git, Path source, String text) throws Exception {
        Files.writeString(source.resolve("sample.txt"), text);
        git.add().addFilepattern("sample.txt").call();
        return git.commit().setMessage(text.trim()).setAuthor(TEST).setCommitter(TEST).call().getName();
    }

    private static RemoteRefUpdate.Status push(Git git) throws Exception {
        return git.push().setRemote("origin").setRefSpecs(new RefSpec(BRANCH + ":" + BRANCH)).call()
                .iterator().next().getRemoteUpdate(BRANCH).getStatus();
    }

    private static String command(Path directory, String... args) throws Exception {
        var command = new java.util.ArrayList<String>();
        command.add("git");
        command.addAll(java.util.List.of(args));
        ProcessBuilder process = new ProcessBuilder(command).directory(directory.toFile()).redirectErrorStream(true);
        process.environment().put("GIT_CONFIG_NOSYSTEM", "1");
        process.environment().put("GIT_CONFIG_GLOBAL", directory.resolve("unused-test-config").toString());
        Process child = process.start();
        String output = new String(child.getInputStream().readAllBytes(), java.nio.charset.StandardCharsets.UTF_8);
        if (child.waitFor() != 0) throw new IOException(output);
        return output.trim();
    }

    private static void expect(boolean passed, String label) {
        if (!passed) throw new AssertionError(label);
    }
}
