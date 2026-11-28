package fr.ece.autolocapi.config;

import java.nio.file.Paths;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

/** Sert les photos envoyées sur /photos/** depuis le dossier autoloc.photos.dir. */
@Configuration
public class WebConfig implements WebMvcConfigurer {

    @Value("${autoloc.photos.dir:uploads/photos}")
    private String photosDir;

    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        String location = Paths.get(photosDir).toAbsolutePath().normalize().toUri().toString();
        if (!location.endsWith("/")) location += "/";
        registry.addResourceHandler("/photos/**").addResourceLocations(location);
    }
}
