package com.sandovalpurisaca.sistemaclinica.config;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * Convierte los valores que devuelve un procedimiento almacenado
 * (Object) al tipo Java que necesita cada atributo.
 */
public final class Conversor {

    private Conversor() {
    }

    public static Integer entero(Object o) {
        return (o == null) ? null : ((Number) o).intValue();
    }

    public static Long largo(Object o) {
        return (o == null) ? null : ((Number) o).longValue();
    }

    public static String texto(Object o) {
        return (o == null) ? null : o.toString();
    }

    public static BigDecimal decimal(Object o) {
        if (o == null) return null;
        if (o instanceof BigDecimal b) return b;
        return new BigDecimal(o.toString());
    }

    public static Boolean logico(Object o) {
        if (o == null) return null;
        if (o instanceof Boolean b) return b;
        if (o instanceof Number n) return n.intValue() != 0;
        if (o instanceof byte[] bytes) return bytes.length > 0 && bytes[0] != 0;
        return Boolean.parseBoolean(o.toString());
    }

    public static LocalDate fecha(Object o) {
        if (o == null) return null;
        if (o instanceof LocalDate d) return d;
        if (o instanceof java.sql.Date d) return d.toLocalDate();
        if (o instanceof LocalDateTime dt) return dt.toLocalDate();
        if (o instanceof java.util.Date d) return new java.sql.Date(d.getTime()).toLocalDate();
        return LocalDate.parse(o.toString());
    }

    public static LocalDateTime fechaHora(Object o) {
        if (o == null) return null;
        if (o instanceof LocalDateTime dt) return dt;
        if (o instanceof java.sql.Timestamp ts) return ts.toLocalDateTime();
        if (o instanceof java.util.Date d) return new java.sql.Timestamp(d.getTime()).toLocalDateTime();
        return LocalDateTime.parse(o.toString().replace(' ', 'T'));
    }
}
