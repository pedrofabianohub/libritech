package br.edu.libritech.service;

import java.io.File;
import java.io.IOException;
import java.io.OutputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;

public final class BackupService {
    public Path gerar(String usuario, char[] senha, String destino) throws IOException {
        Path arquivo = Path.of(destino).toAbsolutePath();
        Path pasta = arquivo.getParent();
        if (pasta == null || !Files.isDirectory(pasta)) {
            throw new IOException("A pasta de destino do backup nao existe.");
        }

        Path temporario = Files.createTempFile(pasta, ".libritech-backup-", ".tmp");
        String conteudoConfig = "[client]\nuser=" + valorOpcaoMysql(usuario)
                + "\npassword=" + valorOpcaoMysql(new String(senha)) + "\nhost=127.0.0.1\n";
        String comando = "umask 077; config=$(mktemp); "
                + "trap 'rm -f \"$config\"' EXIT; cat > \"$config\"; "
                + "mysqldump --defaults-extra-file=\"$config\" --single-transaction "
                + "--no-tablespaces --databases db_libritech";
        ProcessBuilder builder = new ProcessBuilder(
                "docker", "compose", "exec", "-T", "db", "sh", "-c", comando);
        builder.directory(new File(System.getProperty("user.dir")));
        builder.redirectOutput(temporario.toFile());
        builder.redirectError(ProcessBuilder.Redirect.PIPE);

        boolean concluido = false;
        try {
            Process processo = builder.start();
            try (OutputStream entrada = processo.getOutputStream()) {
                entrada.write(conteudoConfig.getBytes(StandardCharsets.UTF_8));
            }
            String erro;
            try (var stream = processo.getErrorStream()) {
                erro = new String(stream.readAllBytes(), StandardCharsets.UTF_8);
            }
            try {
                int codigo = processo.waitFor();
                if (codigo != 0) {
                    throw new IOException(erro.isBlank()
                            ? "O MySQL recusou ou nao conseguiu gerar o backup (codigo " + codigo + ")."
                            : erro.trim());
                }
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
                throw new IOException("Backup interrompido.", e);
            }
            Files.move(temporario, arquivo, StandardCopyOption.REPLACE_EXISTING);
            concluido = true;
            return arquivo;
        } finally {
            if (!concluido) Files.deleteIfExists(temporario);
        }
    }

    private static String valorOpcaoMysql(String valor) {
        if (valor.indexOf('\n') >= 0 || valor.indexOf('\r') >= 0) {
            throw new IllegalArgumentException("Credenciais invalidas para o backup.");
        }
        return "\"" + valor.replace("\\", "\\\\").replace("\"", "\\\"") + "\"";
    }
}
