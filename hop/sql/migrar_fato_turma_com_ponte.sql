-- Migracao do esquema estrela existente para representar varios docentes por turma.
-- Execute no banco dw_universidade antes de rodar hop/fato_turma.hpl.
BEGIN;

DO $$
BEGIN
  IF to_regclass('public.fato_turma') IS NULL THEN
    RAISE EXCEPTION 'Tabela public.fato_turma nao existe; crie primeiro o esquema estrela.';
  END IF;

  IF EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'fato_turma'
      AND column_name = 'sk_professor'
  ) THEN
    IF EXISTS (
      SELECT 1
      FROM public.fato_turma
      WHERE sk_professor IS NOT NULL
    ) THEN
      RAISE EXCEPTION
        'fato_turma contem sk_professor preenchido. Migre esses vinculos para a ponte antes de remover a coluna.';
    END IF;

    ALTER TABLE public.fato_turma DROP COLUMN sk_professor;
  END IF;
END $$;

CREATE TABLE IF NOT EXISTS public.bridge_turma_professor (
  sk_fato INT NOT NULL REFERENCES public.fato_turma(sk_fato) ON DELETE CASCADE,
  sk_professor INT NOT NULL REFERENCES public.dim_professor(sk_professor),
  PRIMARY KEY (sk_fato, sk_professor)
);

CREATE TABLE IF NOT EXISTS public.etl_docente_nao_encontrado (
  id_erro BIGSERIAL PRIMARY KEY,
  sk_fato INT NOT NULL REFERENCES public.fato_turma(sk_fato) ON DELETE CASCADE,
  codigo_turma VARCHAR(50) NOT NULL,
  nome_informado VARCHAR(255)
);

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'etl_user') THEN
    EXECUTE 'GRANT SELECT, INSERT, UPDATE, DELETE, TRUNCATE ON TABLE public.bridge_turma_professor, public.etl_docente_nao_encontrado TO etl_user';
    EXECUTE 'GRANT USAGE, SELECT ON SEQUENCE public.etl_docente_nao_encontrado_id_erro_seq TO etl_user';
  END IF;
END $$;

COMMIT;
