package learning.platform;

import java.io.IOException;
import java.util.UUID;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import org.slf4j.MDC;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

/** Correlation ID associates logs with one request. Do not include secrets in identifiers. */
@Component
class CorrelationFilter extends OncePerRequestFilter {
    @Override protected void doFilterInternal(HttpServletRequest req,HttpServletResponse res,FilterChain chain) throws ServletException,IOException {
        String provided=req.getHeader("X-Request-Id");
        // Validate user-controlled log metadata to avoid arbitrary/newline injection.
        String id=provided!=null && provided.matches("[A-Za-z0-9-]{1,64}")?provided:UUID.randomUUID().toString();
        MDC.put("requestId",id);
        res.setHeader("X-Request-Id",id);
        try{chain.doFilter(req,res);}finally{MDC.remove("requestId");}
    }
}
