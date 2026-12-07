SELECT
    TRIM(REPLACE(TB1.OP, '''', '')) AS PK_OP,

    MAX(TRIM(REPLACE(TB1.PRODUTO, '''', ''))) AS PRODUTO,

    MAX(TRIM(REPLACE(TB1.DESC_PRODUTO, '''', ''))) AS DESC_PRODUTO,

    MAX(TRIM(TB3.ARM_PRD)) AS ARM_PRD,

    MAX(TRIM(TB3.FM)) AS FAMILIA,
    
    MAX(
        CASE
            WHEN TRIM(TB3.DESC_PRODUTO) LIKE 'CIL%'
              OR TRIM(TB3.DESC_PRODUTO) LIKE 'ACUMULADOR%'
                THEN 'CILINDRO'

            WHEN TB3.GP LIKE '2%'
              OR TB3.GP LIKE '3%'
                THEN 'VALVULA'

            WHEN TB3.GP LIKE '4%'
                THEN 'TRATAMENTO DE AR'

            ELSE 'OUTROS'
        END
    ) AS TIPO_FAMILIA,

    MAX(
    TRY_CONVERT(
        DATE,
        REPLACE(TB1.DT_FIM, '''', ''),
        103
    )
    ) AS DT_FIM,

    (
    SELECT STRING_AGG(X.MATRICULA, ', ')
    FROM (
        SELECT DISTINCT
            TRIM(REPLACE(TB1B.MATRICULA, '''', '')) AS MATRICULA
        FROM TOTVS..View_MATA681_2 TB1B
        WHERE TRIM(REPLACE(TB1B.OP, '''', ''))
            = TRIM(REPLACE(TB1.OP, '''', ''))
          AND TB1B.OPERACAO = '''99'
    ) X
    ) AS MATRICULAS,

    (
    SELECT STRING_AGG(X.NOME_OPERADOR, ', ')
    FROM (
        SELECT DISTINCT
            TRIM(REPLACE(TB1B.NOME_OPERADOR, '''', '')) AS NOME_OPERADOR
        FROM TOTVS..View_MATA681_2 TB1B
        WHERE TRIM(REPLACE(TB1B.OP, '''', ''))
            = TRIM(REPLACE(TB1.OP, '''', ''))
          AND TB1B.OPERACAO = '''99'
    ) X
    ) AS OPERADORES,

    MAX(
        TRY_CONVERT(
            DECIMAL(10,2),
            REPLACE(TB1.QTD_OP, '''', '')
        )
    ) AS QTD_OP,

    SUM(
        TRY_CONVERT(
            DECIMAL(10),
            REPLACE(TB1.QTD_PROD, '''', '')
        )
    ) AS QTD_PROD,

    MAX(TRIM(REPLACE(TB2.TEMPO, '''', ''))) AS TEMPO,

    CAST(
        MAX(
            TRY_CONVERT(
                DECIMAL(10,2),
                REPLACE(TB2.TEMPO, '''', '')
            )
        ) / 60
    AS DECIMAL(10,2)) AS TEMP_HR_EST,

    CAST(
        (
            MAX(
                TRY_CONVERT(
                    DECIMAL(10,2),
                    REPLACE(TB2.TEMPO, '''', '')
                )
            ) / 60
        )
        *
        MAX(
            TRY_CONVERT(
                DECIMAL(10,2),
                REPLACE(TB1.QTD_OP, '''', '')
            )
        )
    AS DECIMAL(10,2)) AS TEMP_TT_EST,

    CAST(
        SUM(
            DATEDIFF(
                MINUTE,
                TRY_CONVERT(
                    DATETIME,
                    TRIM(REPLACE(TB1.DT_INI, '''', '')) + ' ' +
                    TRIM(REPLACE(TB1.HORA_INI, '''', '')),
                    103
                ),
                TRY_CONVERT(
                    DATETIME,
                    TRIM(REPLACE(TB1.DT_FIM, '''', '')) + ' ' +
                    TRIM(REPLACE(TB1.HORA_FIM, '''', '')),
                    103
                )
            )
        ) / 60.0
    AS DECIMAL(10,2)) AS TEMP_APO_HR,

    CAST(
        (
            SUM(
                DATEDIFF(
                    MINUTE,
                    TRY_CONVERT(
                        DATETIME,
                        TRIM(REPLACE(TB1.DT_INI, '''', '')) + ' ' +
                        TRIM(REPLACE(TB1.HORA_INI, '''', '')),
                        103
                    ),
                    TRY_CONVERT(
                        DATETIME,
                        TRIM(REPLACE(TB1.DT_FIM, '''', '')) + ' ' +
                        TRIM(REPLACE(TB1.HORA_FIM, '''', '')),
                        103
                    )
                )
            ) / 60.0
        )
        -
        (
            (
                MAX(
                    TRY_CONVERT(
                        DECIMAL(10,2),
                        REPLACE(TB2.TEMPO, '''', '')
                    )
                ) / 60
            )
            *
            MAX(
                TRY_CONVERT(
                    DECIMAL(10,2),
                    REPLACE(TB1.QTD_OP, '''', '')
                )
            )
        )
    AS DECIMAL(10,2)) AS DIF_HR

FROM TOTVS..View_MATA681_2 TB1

LEFT JOIN TOTVS..View_PCP_3 TB2
    ON TRIM(REPLACE(TB2.PK_OP, '''', ''))
     = TRIM(REPLACE(TB1.OP, '''', ''))

LEFT JOIN TOTVS..View_PRODUTOS TB3
    ON TRIM(TB3.ID_PRODUTO)
     = TRIM(REPLACE(TB1.PRODUTO, '''', ''))

WHERE TB1.OPERACAO = '''99'

GROUP BY
    TRIM(REPLACE(TB1.OP, '''', ''))

ORDER BY
    PK_OP