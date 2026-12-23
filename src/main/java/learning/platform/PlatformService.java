package learning.platform;

import java.util.*;
import jakarta.validation.constraints.*;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.bind.annotation.*;
import io.micrometer.core.instrument.MeterRegistry;
import jakarta.validation.Valid;

record Release(String version,String environment){}
record WorkRequest(@NotBlank @Size(max=100) String reference,@Min(1) @Max(100) int units){}
record WorkResponse(String reference,int units,String result){}

/** Stateless business service: no per-pod mutable work state, so replicas are interchangeable. */
@Service
class PlatformService {
    private final String release;
    private final String environment;
    private final MeterRegistry metrics;
    PlatformService(@Value("${app.release}") String release,@Value("${app.environment}") String environment,MeterRegistry metrics){
        this.release=release;this.environment=environment;this.metrics=metrics;
    }
    Release release(){return new Release(release,environment);}
    WorkResponse validate(WorkRequest request){
        // The same valid request produces the same result on any replica. This does not persist a job.
        metrics.counter("platform.work.validated").increment();
        return new WorkResponse(request.reference().strip(),request.units(),"ACCEPTABLE");
    }
}

@RestController @RequestMapping("/api")
class PlatformController {
    private final PlatformService service;
    PlatformController(PlatformService service){this.service=service;}
    @GetMapping("/release") Release release(){return service.release();}
    @PostMapping("/validate") WorkResponse validate(@Valid @RequestBody WorkRequest request){return service.validate(request);}
}
