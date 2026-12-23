package learning.platform;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.web.servlet.MockMvc;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;
@SpringBootTest(properties={"app.release=test-version","app.environment=test"}) @AutoConfigureMockMvc
class PlatformTest {
    @Autowired MockMvc mvc;
    @Test void configurationAndRequestId() throws Exception{
        mvc.perform(get("/api/release").header("X-Request-Id","learn-123"))
            .andExpect(status().isOk()).andExpect(header().string("X-Request-Id","learn-123"))
            .andExpect(jsonPath("$.version").value("test-version"));
    }
    @Test void validatesWork() throws Exception{
        mvc.perform(post("/api/validate").contentType("application/json").content("{\"reference\":\"demo\",\"units\":2}"))
            .andExpect(status().isOk()).andExpect(jsonPath("$.result").value("ACCEPTABLE"));
        mvc.perform(post("/api/validate").contentType("application/json").content("{\"reference\":\"demo\",\"units\":101}"))
            .andExpect(status().isBadRequest());
    }
    @Test void probes() throws Exception{
        mvc.perform(get("/actuator/health/liveness")).andExpect(status().isOk());
        mvc.perform(get("/actuator/health/readiness")).andExpect(status().isOk());
    }
}
