package examples;

import com.oracle.bmc.auth.okeworkloadidentity.OkeWorkloadIdentityAuthenticationDetailsProvider;
import com.oracle.bmc.objectstorage.ObjectStorage;
import com.oracle.bmc.objectstorage.ObjectStorageClient;
import com.oracle.bmc.objectstorage.requests.DeleteObjectRequest;
import com.oracle.bmc.objectstorage.requests.GetObjectRequest;
import com.oracle.bmc.objectstorage.requests.PutObjectRequest;
import com.oracle.bmc.objectstorage.responses.GetObjectResponse;
import java.io.ByteArrayInputStream;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.UUID;

import io.github.cdimascio.dotenv.Dotenv;

public class BucketOperations {
    public static void main(String[] args) {
        System.out.println("Starting OCI Object Storage Bucket Operations...");

        Dotenv dotenv = Dotenv.configure().ignoreIfMissing().load();

        String namespaceName = dotenv.get("NAMESPACE_ENV");
        String bucketName = dotenv.get("BUCKET_ENV");

        // Fallback to system environment variables if not found in .env (e.g. in
        // Kubernetes)
        if (namespaceName == null) {
            namespaceName = System.getenv("NAMESPACE_ENV");
        }
        if (bucketName == null) {
            bucketName = System.getenv("BUCKET_ENV");
        }

        if (namespaceName == null || bucketName == null) {
            System.err.println("Error: NAMESPACE_ENV and BUCKET_ENV environment variables must be set.");
            System.exit(1);
        }

        try {
            // Use OKE Workload Identity for authentication
            OkeWorkloadIdentityAuthenticationDetailsProvider provider = new OkeWorkloadIdentityAuthenticationDetailsProvider.OkeWorkloadIdentityAuthenticationDetailsProviderBuilder()
                    .build();

            ObjectStorage client = ObjectStorageClient.builder().build(provider);

            String objectName = "test-file-" + UUID.randomUUID().toString() + ".txt";
            String content = "Hello, OCI Object Storage! This file was created by an app running in OKE.";

            // 1. Create File (PutObject)
            System.out.println("Creating file: " + objectName);
            PutObjectRequest putObjectRequest = PutObjectRequest.builder()
                    .namespaceName(namespaceName)
                    .bucketName(bucketName)
                    .objectName(objectName)
                    .putObjectBody(new ByteArrayInputStream(content.getBytes(StandardCharsets.UTF_8)))
                    .build();
            client.putObject(putObjectRequest);
            System.out.println("File created successfully.");

            // 2. Read File (GetObject)
            System.out.println("Reading file: " + objectName);
            GetObjectRequest getObjectRequest = GetObjectRequest.builder()
                    .namespaceName(namespaceName)
                    .bucketName(bucketName)
                    .objectName(objectName)
                    .build();
            GetObjectResponse getObjectResponse = client.getObject(getObjectRequest);

            try (InputStream inputStream = getObjectResponse.getInputStream()) {
                String readContent = new String(inputStream.readAllBytes(), StandardCharsets.UTF_8);
                System.out.println("File content: " + readContent);
            }

            // 3. Delete File (DeleteObject)
            System.out.println("Deleting file: " + objectName);
            DeleteObjectRequest deleteObjectRequest = DeleteObjectRequest.builder()
                    .namespaceName(namespaceName)
                    .bucketName(bucketName)
                    .objectName(objectName)
                    .build();
            client.deleteObject(deleteObjectRequest);
            System.out.println("File deleted successfully.");

            client.close();

        } catch (Exception e) {
            System.err.println("Error during Object Storage operations: " + e.getMessage());
            e.printStackTrace();
            System.exit(1);
        }
    }
}
