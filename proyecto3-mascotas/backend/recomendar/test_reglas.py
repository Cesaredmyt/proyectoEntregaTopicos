"""Pruebas de las reglas de seguridad.

Se corren sin Docker y sin scikit-learn, porque reglas.py no depende del modelo:
    cd backend/recomendar
    python -m unittest -v
"""
import unittest

from reglas import NIVELES, REGLAS, nivel_minimo


def caso(**cambios):
    # Un caso sano: ninguna regla debería aplicar.
    base = {
        "especie": "perro",
        "edad_meses": 36,
        "sintoma": "picazon",
        "horas_sintoma": 2,
        "come_y_toma": 1,
        "sangrado_convulsion": 0,
        "vacunas_al_dia": 1,
        "medicacion": "sin_medicacion",
    }
    base.update(cambios)
    return base


class ReglasTest(unittest.TestCase):
    def test_caso_sano_queda_en_leve(self):
        self.assertEqual(nivel_minimo(caso()), ("leve", []))

    def test_sangrado_es_urgente(self):
        nivel, razones = nivel_minimo(caso(sangrado_convulsion=1))
        self.assertEqual(nivel, "urgente")
        self.assertIn("sangrado o convulsión", razones)

    def test_dificultad_para_respirar_es_urgente(self):
        self.assertEqual(nivel_minimo(caso(sintoma="dificultad_respirar"))[0], "urgente")

    def test_cria_con_vomito_mas_de_12_horas(self):
        self.assertEqual(nivel_minimo(caso(edad_meses=2, sintoma="vomito", horas_sintoma=13))[0], "prioritaria")
        self.assertEqual(nivel_minimo(caso(edad_meses=2, sintoma="vomito", horas_sintoma=12))[0], "leve")

    def test_sin_comer_ni_beber_desde_las_24_horas(self):
        # Las dos reglas de 24 horas incluyen el límite: con 24 horas exactas ya aplica.
        self.assertEqual(nivel_minimo(caso(come_y_toma=0, horas_sintoma=24))[0], "prioritaria")
        self.assertEqual(nivel_minimo(caso(come_y_toma=0, horas_sintoma=23))[0], "leve")

    def test_gato_sin_comer_desde_las_24_horas(self):
        # Al gato basta con que no coma (aunque tome agua), por el riesgo de lipidosis hepática.
        self.assertEqual(nivel_minimo(caso(especie="gato", sintoma="no_come", horas_sintoma=24))[0], "prioritaria")
        self.assertEqual(nivel_minimo(caso(especie="gato", sintoma="no_come", horas_sintoma=23))[0], "leve")

    def test_cachorro_sin_vacunas_con_diarrea_es_urgente(self):
        nivel, _ = nivel_minimo(caso(edad_meses=4, vacunas_al_dia=0, sintoma="diarrea"))
        self.assertEqual(nivel, "urgente")

    def test_cachorro_vacunado_no_dispara_parvovirus(self):
        self.assertEqual(nivel_minimo(caso(edad_meses=4, sintoma="diarrea"))[0], "leve")

    def test_gana_el_nivel_mas_alto(self):
        # Aplican dos reglas (prioritaria y urgente): se queda la más alta y se guardan las dos razones.
        nivel, razones = nivel_minimo(caso(especie="gato", sintoma="no_come", horas_sintoma=30,
                                           sangrado_convulsion=1))
        self.assertEqual(nivel, "urgente")
        self.assertEqual(len(razones), 2)

    def test_ninguna_regla_baja_el_nivel(self):
        # Cada regla devuelve None o un nivel válido mayor que "leve": las reglas solo suben.
        casos = [caso(), caso(sangrado_convulsion=1), caso(come_y_toma=0, horas_sintoma=48),
                 caso(especie="gato", sintoma="no_come", horas_sintoma=24)]
        for c in casos:
            for regla in REGLAS:
                resultado = regla(c)
                if resultado is not None:
                    self.assertIn(resultado[0], NIVELES)
                    self.assertGreater(NIVELES.index(resultado[0]), NIVELES.index("leve"))


if __name__ == "__main__":
    unittest.main()
