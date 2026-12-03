package app.form.cad;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.nio.file.Files;
import java.nio.file.Path;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;
import tools.jackson.databind.json.JsonMapper;

class CadControllerTest {
    @TempDir Path directory;

    @Test
    void protectsRestrictedAndSyntheticFilesEvenWhenTheyAppearInTheIndex() throws Exception {
        String legacy = model("official", "");
        String restricted = model("restricted", engineering("restricted", "external-reference"));
        String fixture = model("fixture", engineering("test-only", "synthetic"));
        String mislabeled = model("mislabeled", engineering("local-evaluation", "synthetic"));
        String extra = model("extra", "");
        index(String.join(",", legacy, restricted, fixture, mislabeled, extra));
        for (String id : new String[] {"official", "restricted", "fixture", "mislabeled", "extra"}) {
            Files.write(directory.resolve(id + ".glb"), new byte[20]);
        }
        var cad = new CadController(directory.toString(), "official,restricted,fixture,mislabeled", JsonMapper.builder().build());

        var catalog = cad.catalog();
        assertEquals(1, catalog.getBody().path("models").size());
        assertEquals("official", catalog.getBody().path("models").get(0).path("id").asString());
        assertEquals(HttpStatus.OK, cad.model("official").getStatusCode());
        for (String id : new String[] {"restricted", "fixture", "mislabeled", "extra", "../official"}) {
            assertEquals(HttpStatus.NOT_FOUND,
                    assertThrows(ResponseStatusException.class, () -> cad.model(id)).getStatusCode());
        }
    }

    @Test
    void rejectsDuplicateIdsMalformedIndexesAndSizeMismatches() throws Exception {
        var cad = new CadController(directory.toString(), "official", JsonMapper.builder().build());
        String official = model("official", "");
        index(official + "," + official);
        assertThrows(ResponseStatusException.class, cad::catalog);
        Files.writeString(directory.resolve("index.json"), "[");
        assertThrows(ResponseStatusException.class, cad::catalog);
        index(official);
        assertThrows(ResponseStatusException.class, () -> cad.model("official"));
        Files.write(directory.resolve("official.glb"), new byte[21]);
        assertThrows(ResponseStatusException.class, () -> cad.model("official"));
    }

    private void index(String models) throws Exception {
        Files.writeString(directory.resolve("index.json"), "{\"version\":1,\"models\":[" + models + "]}");
    }

    private static String model(String id, String details) {
        return "{\"id\":\"" + id + "\",\"bytes\":20,\"glbSha256\":\"" + "a".repeat(64)
                + "\",\"source\":{\"useStatus\":\"internal-evaluation\"}" + details + "}";
    }

    private static String engineering(String access, String accuracy) {
        return ",\"engineering\":{\"access\":\"" + access + "\",\"accuracy\":\"" + accuracy
                + "\",\"assetRevision\":\"" + "a".repeat(64) + "\"}";
    }
}
