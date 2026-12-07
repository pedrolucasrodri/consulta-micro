--Produto, apontamento, tempo de montagem e tempo de estrutura

SELECT
    TRIM(REPLACE(TB1.OP, '''', ''))             AS PK_OP,
    TRIM(REPLACE(TB1.PRODUTO, '''', ''))        AS PRODUTO,
    TRIM(REPLACE(TB1.DESC_PRODUTO, '''', ''))   AS DESC_PRODUTO,
    TRIM(REPLACE(TB1.QTD_OP, '''', ''))         AS QTD_OP,
    TRIM(REPLACE(TB1.QTD_PROD, '''', ''))       AS QTD_PROD,
    TRIM(REPLACE(TB1.DT_INI, '''', ''))         AS DT_INI,
    TRIM(REPLACE(TB1.HORA_INI, '''', ''))       AS HORA_INI,
    TRIM(REPLACE(TB1.DT_FIM, '''', ''))         AS DT_FIM,
    TRIM(REPLACE(TB1.HORA_FIM, '''', ''))       AS HORA_FIM,
    TRIM(REPLACE(TB1.MATRICULA, '''', ''))      AS MATRICULA,
    TRIM(REPLACE(TB1.NOME_OPERADOR, '''', ''))  AS NOME_OPERADOR,
    TRIM(REPLACE(TB2.TEMPO, '''', ''))          AS TEMPO,

    CAST(
        TRY_CONVERT(DECIMAL(10,2), REPLACE(TB2.TEMPO, '''', '')) / 60
        AS DECIMAL(10,2)
    ) AS TEMP_HR_EST,

    CAST(
        (
            TRY_CONVERT(DECIMAL(10,2), REPLACE(TB2.TEMPO, '''', '')) / 60
        ) * TRY_CONVERT(DECIMAL(10,2), REPLACE(TB1.QTD_PROD, '''', ''))
        AS DECIMAL(10,2)
    ) AS TEMP_TT_EST,

    CAST(
        DATEDIFF(
            MINUTE,
            TRY_CONVERT(DATETIME,
                TRIM(REPLACE(TB1.DT_INI, '''', '')) + ' ' +
                TRIM(REPLACE(TB1.HORA_INI, '''', '')),
                103
            ),
            TRY_CONVERT(DATETIME,
                TRIM(REPLACE(TB1.DT_FIM, '''', '')) + ' ' +
                TRIM(REPLACE(TB1.HORA_FIM, '''', '')),
                103
            )
        ) / 60.0
    AS DECIMAL(10,2)) AS TEMP_APO_HR,

    CAST(
        (
            DATEDIFF(
                MINUTE,
                TRY_CONVERT(DATETIME,
                    TRIM(REPLACE(TB1.DT_INI, '''', '')) + ' ' +
                    TRIM(REPLACE(TB1.HORA_INI, '''', '')),
                    103
                ),
                TRY_CONVERT(DATETIME,
                    TRIM(REPLACE(TB1.DT_FIM, '''', '')) + ' ' +
                    TRIM(REPLACE(TB1.HORA_FIM, '''', '')),
                    103
                )
            ) / 60.0
        )
        -
        (
            (TRY_CONVERT(DECIMAL(10,2), REPLACE(TB2.TEMPO, '''', '')) / 60)
            * TRY_CONVERT(DECIMAL(10,2), REPLACE(TB1.QTD_PROD, '''', ''))
        )
    AS DECIMAL(10,2)) AS DIF_HR

FROM TOTVS..View_MATA681_2 TB1

LEFT JOIN TOTVS..View_PCP_3 TB2
    ON TRIM(REPLACE(TB2.PK_OP, '''', ''))
     = TRIM(REPLACE(TB1.OP, '''', ''))

WHERE TB1.OPERACAO = '''99'
ORDER BY OP