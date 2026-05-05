package servlet;

import java.io.*;
import java.net.Socket;
import java.util.Base64;

public class EmailUtil {

    private static final String FROM_EMAIL  = "cartit312@gmail.com";
    private static final String APP_PASSWORD = "ufde qxsq pwtr mvma";
    private static final String SMTP_HOST   = "smtp.gmail.com";
    private static final int    SMTP_PORT   = 587;

    public static void sendEmail(String toEmail, String subject, String htmlBody) {
        new Thread(() -> {
            try {
                // Connect
                Socket socket = new Socket(SMTP_HOST, SMTP_PORT);
                BufferedReader reader = new BufferedReader(
                    new InputStreamReader(socket.getInputStream()));
                PrintWriter writer = new PrintWriter(
                    new OutputStreamWriter(socket.getOutputStream()), true);

                // Read greeting
                readResponse(reader);

                // EHLO
                writer.println("EHLO smtp.gmail.com");
                readMultiResponse(reader);

                // STARTTLS
                writer.println("STARTTLS");
                readResponse(reader);

                // Upgrade to TLS
                javax.net.ssl.SSLSocketFactory sf =
                    (javax.net.ssl.SSLSocketFactory) javax.net.ssl.SSLSocketFactory.getDefault();
                javax.net.ssl.SSLSocket sslSocket =
                    (javax.net.ssl.SSLSocket) sf.createSocket(
                        socket, SMTP_HOST, SMTP_PORT, true);
                sslSocket.startHandshake();

                BufferedReader tlsReader = new BufferedReader(
                    new InputStreamReader(sslSocket.getInputStream()));
                PrintWriter tlsWriter = new PrintWriter(
                    new OutputStreamWriter(sslSocket.getOutputStream()), true);

                // EHLO again after TLS
                tlsWriter.println("EHLO smtp.gmail.com");
                readMultiResponse(tlsReader);

                // AUTH LOGIN
                tlsWriter.println("AUTH LOGIN");
                readResponse(tlsReader);

                tlsWriter.println(Base64.getEncoder().encodeToString(
                    FROM_EMAIL.getBytes()));
                readResponse(tlsReader);

                tlsWriter.println(Base64.getEncoder().encodeToString(
                    APP_PASSWORD.getBytes()));
                String authResponse = readResponse(tlsReader);
                if (!authResponse.startsWith("235")) {
                    System.err.println("Auth failed: " + authResponse);
                    sslSocket.close();
                    socket.close();
                    return;
                }

                // MAIL FROM
                tlsWriter.println("MAIL FROM:<" + FROM_EMAIL + ">");
                readResponse(tlsReader);

                // RCPT TO
                tlsWriter.println("RCPT TO:<" + toEmail + ">");
                readResponse(tlsReader);

                // DATA
                tlsWriter.println("DATA");
                readResponse(tlsReader);

                // Build email
                String encodedSubject = "=?UTF-8?B?" +
                    Base64.getEncoder().encodeToString(subject.getBytes("UTF-8")) + "?=";

                tlsWriter.println("From: Cart.It <" + FROM_EMAIL + ">");
                tlsWriter.println("To: " + toEmail);
                tlsWriter.println("Subject: " + encodedSubject);
                tlsWriter.println("MIME-Version: 1.0");
                tlsWriter.println("Content-Type: text/html; charset=UTF-8");
                tlsWriter.println("Content-Transfer-Encoding: base64");
                tlsWriter.println();

                // Send body in base64 chunks
                String encodedBody = Base64.getEncoder().encodeToString(
                    htmlBody.getBytes("UTF-8"));
                int chunkSize = 76;
                for (int i = 0; i < encodedBody.length(); i += chunkSize) {
                    tlsWriter.println(encodedBody.substring(
                        i, Math.min(i + chunkSize, encodedBody.length())));
                }

                // End DATA
                tlsWriter.println(".");
                readResponse(tlsReader);

                // QUIT
                tlsWriter.println("QUIT");

                tlsWriter.close();
                tlsReader.close();
                sslSocket.close();
                socket.close();

                System.out.println("✅ Email sent to: " + toEmail);

            } catch (Exception e) {
                System.err.println("❌ Email failed: " + e.getMessage());
                e.printStackTrace();
            }
        }).start();
    }

    private static String readResponse(BufferedReader reader) throws IOException {
        StringBuilder sb = new StringBuilder();
        String line;
        while ((line = reader.readLine()) != null) {
            sb.append(line);
            // Single line response — stop reading
            if (line.length() >= 4 && line.charAt(3) == ' ') break;
            if (line.length() < 4) break;
        }
        System.out.println("SMTP: " + sb);
        return sb.toString();
    }

    private static void readMultiResponse(BufferedReader reader) throws IOException {
        String line;
        while ((line = reader.readLine()) != null) {
            System.out.println("SMTP: " + line);
            if (line.length() >= 4 && line.charAt(3) == ' ') break;
        }
    }
}