package br.com.rodrigo.consultorio_medico_api.entity;

import jakarta.validation.Validation;
import jakarta.validation.Validator;
import org.junit.jupiter.api.Test;

import java.time.LocalDate;

import static org.assertj.core.api.Assertions.assertThat;

class RecepcionistaValidationTest {

    private final Validator validator =
            Validation.buildDefaultValidatorFactory().getValidator();

    @Test
    void deveAceitarDataDeContratacaoDeHoje() {
        Recepcionista recepcionista = recepcionista(LocalDate.now());

        assertThat(validator.validate(recepcionista))
                .noneMatch(violacao -> violacao.getPropertyPath().toString()
                        .equals("dataContratacao"));
    }

    @Test
    void deveRejeitarDataDeContratacaoFutura() {
        Recepcionista recepcionista = recepcionista(LocalDate.now().plusDays(1));

        assertThat(validator.validate(recepcionista))
                .anyMatch(violacao -> violacao.getPropertyPath().toString()
                        .equals("dataContratacao"));
    }

    private Recepcionista recepcionista(LocalDate dataContratacao) {
        Recepcionista recepcionista = new Recepcionista();
        recepcionista.setNome("Ana");
        recepcionista.setCpf("12345678901");
        recepcionista.setDataContratacao(dataContratacao);
        return recepcionista;
    }
}
