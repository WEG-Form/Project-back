package app.form.cad;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.LinkOption;
import java.nio.file.Path;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;
import java.util.stream.Collectors;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.http.CacheControl;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;
import tools.jackson.databind.node.ObjectNode;

@RestController
@RequestMapping("/api/cad")
public class CadController {
    private static final MediaType GLB = MediaType.parseMediaType("model/gltf-binary");
    private static final int MAX_INDEX_BYTES = 1024 * 1024;
    private static final int MAX_GLB_BYTES = 32 * 1024 * 1024;

    private final Path directory;
    private final JsonMapper mapper;
    private final Set<String> approvedIds;

    CadController(@Value("${FORM_CAD_DIRECTORY:./.harness/weg-cad/converted}") String directory,
                  @Value("${FORM_CAD_APPROVED_MODELS:od5-b3,od5-b14-ft65,ep02-kk-b3,odg5-fb30}") String approvedIds,
                  JsonMapper mapper) {
        this.directory = Path.of(directory).toAbsolutePath().normalize();
        this.mapper = mapper;
        this.approvedIds = Arrays.stream(approvedIds.split(",")).map(String::strip)
                .filter(CadController::validId).collect(Collectors.toUnmodifiableSet());
    }

    @GetMapping
    ResponseEntity<JsonNode> catalog() throws IOException {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore().cachePrivate())
                .contentType(MediaType.APPLICATION_JSON).body(approvedIndex());
    }

    @GetMapping("/{id}/model.glb")
    ResponseEntity<Resource> model(@PathVariable String id) throws IOException {
        if (!validId(id) || !approvedIds.contains(id)) throw missing();
        for (JsonNode model : approvedIndex().path("models")) {
            if (id.equals(model.path("id").asString())) {
                Path path = file(id + ".glb");
                long bytes = Files.size(path);
                if (bytes != model.path("bytes").asLong()) throw missing();
                return ResponseEntity.ok().cacheControl(CacheControl.noStore().cachePrivate())
                        .contentType(GLB).contentLength(bytes).body(new FileSystemResource(path));
            }
        }
        throw missing();
    }

    private ObjectNode approvedIndex() throws IOException {
        JsonNode index;
        try (var stream = Files.newInputStream(file("index.json"), LinkOption.NOFOLLOW_LINKS)) {
            byte[] bytes = stream.readNBytes(MAX_INDEX_BYTES + 1);
            if (bytes.length > MAX_INDEX_BYTES) throw missing();
            index = mapper.readTree(bytes);
        } catch (tools.jackson.core.JacksonException malformed) {
            throw missing();
        }
        JsonNode models = index.path("models");
        if (!index.path("version").isIntegralNumber() || index.path("version").asInt() != 1
                || !models.isArray() || models.size() > 128) throw missing();

        ObjectNode result = mapper.createObjectNode();
        result.put("version", 1);
        var visible = result.putArray("models");
        Set<String> seen = new HashSet<>();
        for (JsonNode model : models) {
            String id = model.path("id").asString("");
            if (!validId(id) || !seen.add(id)) throw missing();
            if (approvedIds.contains(id) && eligible(model)) visible.add(model);
        }
        return result;
    }

    private static boolean eligible(JsonNode model) {
        JsonNode engineering = model.path("engineering");
        JsonNode bytes = model.path("bytes");
        String hash = model.path("glbSha256").asString("");
        return (engineering.isMissingNode() || ("local-evaluation".equals(engineering.path("access").asString(""))
                        && !"synthetic".equals(engineering.path("accuracy").asString(""))
                        && hash.equals(engineering.path("assetRevision").asString(""))))
                && "internal-evaluation".equals(model.path("source").path("useStatus").asString(""))
                && hash.matches("[0-9a-f]{64}")
                && bytes.isIntegralNumber() && bytes.asLong() >= 20 && bytes.asLong() <= MAX_GLB_BYTES;
    }

    private static boolean validId(String id) {
        return id.matches("[a-z0-9-]{1,64}");
    }

    private static ResponseStatusException missing() {
        return new ResponseStatusException(HttpStatus.NOT_FOUND);
    }

    private Path file(String name) {
        Path path = directory.resolve(name);
        if (!Files.isRegularFile(path, LinkOption.NOFOLLOW_LINKS)) throw missing();
        return path;
    }

    @ExceptionHandler(ResponseStatusException.class)
    ResponseEntity<Void> missingAsset(ResponseStatusException error) {
        return ResponseEntity.status(error.getStatusCode()).cacheControl(CacheControl.noStore()).build();
    }
}
