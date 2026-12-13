package com.sandovalpurisaca.sistemaclinica.config;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.persistence.AttributeConverter;
import jakarta.persistence.Converter;

import java.util.ArrayList;
import java.util.List;

/**
 * Convierte List&lt;String&gt; a JSON y viceversa para las columnas
 * telefonos/correos de la tabla Medico (MariaDB las guarda como JSON).
 */
@Converter
public class ListaJsonConverter implements AttributeConverter<List<String>, String> {

    private static final ObjectMapper MAPPER = new ObjectMapper();
    private static final TypeReference<List<String>> LISTA = new TypeReference<>() {
    };

    @Override
    public String convertToDatabaseColumn(List<String> lista) {
        if (lista == null || lista.isEmpty()) {
            return null;
        }
        try {
            return MAPPER.writeValueAsString(lista);
        } catch (JsonProcessingException e) {
            throw new IllegalArgumentException("No se pudo convertir la lista a JSON.", e);
        }
    }

    @Override
    public List<String> convertToEntityAttribute(String json) {
        if (json == null || json.isBlank()) {
            return new ArrayList<>();
        }
        try {
            return MAPPER.readValue(json, LISTA);
        } catch (JsonProcessingException e) {
            throw new IllegalArgumentException("No se pudo leer la lista desde JSON.", e);
        }
    }
}
