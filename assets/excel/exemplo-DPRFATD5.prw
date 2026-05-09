#Include "Protheus.Ch"

/*
Caio Pereira
19/02/26
Relatorio de acompanhamento de vendas
Descriçao:

Arquitetura composta por 3 rotinas principais:

DPRFATD1 (MASTER)
- Cria as tabelas de controle se necessário.
- Gera um RUN_ID de execução.
- Cria 24 registros na REL_ACOMP_RUNLOG (OFFSET_MES 0..23) com STATUS='P'.

DPRFATD2 (WORKER)
- Executado em paralelo via Scheduler (1 job por OFFSET_MES).
- Busca um RUN pendente.
- Finaliza com STATUS='O' ou STATUS='E'.

DPRFATD3 (PUBLISH)
- Verifica se os 24 workers terminaram (STATUS='O').
- Publica dados da REL_ACOMP_PART para REL_ACOMP_PUB.
- Marca RUN como PUBLICADO='S'.

DPRFATD4 (stage)
- Marca STATUS='R'.
- Processa o mês correspondente ao OFFSET_MES.
- Grava dados na tabela REL_ACOMP_PART.

Tabelas utilizadas:
REL_ACOMP_RUNLOG  -> controle de execução
REL_ACOMP_PART    -> staging (carga dos workers)
REL_ACOMP_PUB     -> tabela final utilizada pelo BI/relatórios

Observação:
Scheduler executa:
1 MASTER + 24 WORKERS + 1 PUBLISH.
----------------------------------------------------------------------*/

User Function DPRFATD5()

	Local cDirPad		:= "C:\DPRFATD5\"
	Local cTituloR		:= "Relatório de acompanhamento de vendas"
	Local cNomeR		:= "DPRFATD5"
	Local cDescr		:= "Esta rotina tem como objetivo criar um arquivo no formato XLS."
	Local cTipoArq		:= "XML"
	Local nOpcPad		:= 1              
	Local cMsgProc		:= "Aguarde. Gerando relatório..."
	Local cPerg			:= Padr("DPRFATD5",10)
	
    Private oEstilo1    := Nil
    Private oEstilo2    := Nil
    Private oEstilo3    := Nil
    Private oEstilo4    := Nil
    Private oEstilo5    := Nil
    Private oEstilo6    := Nil
	Private oEstilo7	:= Nil
    Private oEstilo8	:= Nil
    Private oEstilo9	:= Nil
    Private oEstiloA	:= Nil
    Private oEstiloB	:= Nil
    
    Private oXml		:= Nil 

    Private cTitulo     := "" 

	MakeDir(cDirPad)

	SaveInter()

		DPRCRIASX1(cPerg)
		
		U_XMLPerg(	cPerg		,; 
					cDirPad		,; 
					{|lEnd, cArquivo| DPRMNTPROP(),DPRPROCESS(cArquivo)},; 
					cTituloR	,; 
					cNomeR		,; 
					cDescr		,;
					cTipoArq	,;
					nOpcPad		,;
					cMsgProc	)           	

	RestInter()					

Return()

/*
Caio Pereira
19/02/26
Funcao que cria objeto excel
*/
Static Function DPRPROCESS(cArquivo)
	
	Local cXml		:= ""
    
	oXML := ExcelXML():New()                                                  
	oXML:SetPageSetup(2,.T.,.F.,0,0,0,0,0,0)
	oXML:SetPrintSetup(9,60)

    LjMsgRun("Por favor aguarde, consultando base de dados...",, {|| DPRFILREG1(),DPRIMPPARAM() })

    Processa({|| DPRIMPREG1()}, "Por favor aguarde, efetuando a impressão...")

	cXml := oXML:GetXML(cArquivo)
	
Return(cXml)

/*
Caio Pereira
19/02/26
Funcao que filtra pedidos para processar o relatorio
*/
Static Function DPRFILREG1()

	If Select("TRB1") > 0
		TRB1->(DbCloseArea())
	EndIf

	BeginSql Alias "TRB1"
        SELECT 
            MES_REF,
            RESPONSAVEL,
            FILIAL,
            PEDIDO,
            PEDIDO_CLIENTE,
            ITEM_CLIENTE,
            PROTOCOLO,
            APROVADO,
            LOG_APV,
            CLIENTE,
            LOJA,
            NOME,
            CNPJ,
            MUN_EST,
            TIPO_PV,
            VENDEDOR,
            ITEM,
            PRODUTO,
            PRODUTO_CLI,
            TIPO_PROD,
            DESC_PROD,
            QTDE_PV,
            SALDO,
            PRECO,
            TOTAL,
            CFOP,
            TES,
            EMISSAO,
            OP_SC,
            DATA_PROG,
            DATA_PREV_FIM,
            DATA_INI,
            DATA_FIM,
            QTDE_OP_SC,
            QTDE_PRODU,
            ORDEM_SEP,
            DATA_SEP_INI,
            DATA_SEP_FIM,
            ORDEM_CONF,
            DATA_CONF_INI,
            DATA_CONF_FIM,
            PREV_FAT,
            DATA_FAT,
            NOTA_FISCAL,
            SERIE,
            SUM(QTDE_FAT) QTDE_FAT,
            SUM(QTDE_FAT)*PRECO_FAT TOTAL_FAT_CALC,
            LOTE_FAT,
            TIPO_FRETE,
            DATA_EXP,
            TRANSP,
            CTE,
            ENT_PREV,
            ENT_REAL,
            STATUS_ATUAL,
            SLA_FAT,
            SLA_EXP,
            SLA_PROD,
            RISCO,
            ATRASO,
            CAUSA,
            DESC_OCO,
            ATU_CLI,
            CANAL,
            PROX_ATU,
            ENCERRADO,
            PENDENCIAS,
            OBS,
            DIAS_PED,
            DIAS_ENT_PREV,
            FNC,
            DATA_MIN
        FROM REL_ACOMP_PUB
        WHERE FILIAL            BETWEEN %Exp:MV_PAR01% AND %Exp:MV_PAR02%
        AND PEDIDO              BETWEEN %Exp:MV_PAR03% AND %Exp:MV_PAR04%
        AND EMISSAO             BETWEEN %Exp:DTOS(MV_PAR05)% AND %Exp:DTOS(MV_PAR06)%
        AND LEFT(VENDEDOR,6)    BETWEEN %Exp:MV_PAR07% AND %Exp:MV_PAR08%
        AND PRODUTO             BETWEEN %Exp:MV_PAR09% AND %Exp:MV_PAR10%
        AND PREV_FAT            BETWEEN %Exp:DTOS(MV_PAR11)% AND %Exp:DTOS(MV_PAR12)%
        AND CLIENTE             BETWEEN %Exp:MV_PAR15% AND %Exp:MV_PAR17%
        AND LOJA                BETWEEN %Exp:MV_PAR16% AND %Exp:MV_PAR18%
    GROUP BY 
        MES_REF,
        RESPONSAVEL,
        FILIAL,
        PEDIDO,
        PEDIDO_CLIENTE,
        ITEM_CLIENTE,
        PROTOCOLO,
        APROVADO,
        LOG_APV,
        CLIENTE,
        LOJA,
        NOME,
        CNPJ,
        MUN_EST,
        TIPO_PV,
        VENDEDOR,
        ITEM,
        PRODUTO,
        PRODUTO_CLI,
        TIPO_PROD,
        DESC_PROD,
        QTDE_PV,
        SALDO,
        PRECO,
        TOTAL,
        CFOP,
        TES,
        EMISSAO,
        OP_SC,
        DATA_PROG,
        DATA_PREV_FIM,
        DATA_INI,
        DATA_FIM,
        QTDE_OP_SC,
        QTDE_PRODU,
        ORDEM_SEP,
        DATA_SEP_INI,
        DATA_SEP_FIM,
        ORDEM_CONF,
        DATA_CONF_INI,
        DATA_CONF_FIM,
        PREV_FAT,
        DATA_FAT,
        NOTA_FISCAL,
        SERIE,
        LOTE_FAT,
        TIPO_FRETE,
        DATA_EXP,
        TRANSP,
        CTE,
        ENT_PREV,
        ENT_REAL,
        STATUS_ATUAL,
        SLA_FAT,
        SLA_EXP,
        SLA_PROD,
        RISCO,
        ATRASO,
        CAUSA,
        DESC_OCO,
        ATU_CLI,
        CANAL,
        PROX_ATU,
        ENCERRADO,
        PENDENCIAS,
        OBS,
        DIAS_PED,
        DIAS_ENT_PREV,
        FNC,
        DATA_MIN,
        PRECO_FAT
    ORDER BY FILIAL,
            PEDIDO,
            ITEM
	EndSql

Return()    

Static Function DPRIMPPARAM()

    Local aParams   := {}
    Local nX        := 0

    aAdd(aParams,{"Filial De?"          ,MV_PAR01})
    aAdd(aParams,{"Filial Ate?"         ,MV_PAR02})
    aAdd(aParams,{"Pedido De?"		    ,MV_PAR03})
    aAdd(aParams,{"Pedido Ate?"		    ,MV_PAR04})
    aAdd(aParams,{"Emissão De ?"	    ,DTOC(MV_PAR05)})
    aAdd(aParams,{"Emissão Ate ?"	    ,DTOC(MV_PAR06)})
    aAdd(aParams,{"Vendedor De?"	    ,MV_PAR07})
    aAdd(aParams,{"Vendedor Ate?"	    ,MV_PAR08})
    aAdd(aParams,{"Produto De?"		    ,MV_PAR09})
    aAdd(aParams,{"Produto Ate?"	    ,MV_PAR10})
    aAdd(aParams,{"Entrega De ?"	    ,DTOC(MV_PAR11)})
    aAdd(aParams,{"Entrega Ate ?"	    ,DTOC(MV_PAR12)})
    aAdd(aParams,{"Responsável De ?"    ,MV_PAR13})
    aAdd(aParams,{"Responsável Ate ?"   ,MV_PAR14})
    aAdd(aParams,{"Cliente De?"		    ,MV_PAR15})
    aAdd(aParams,{"Loja De?"		    ,MV_PAR16})
    aAdd(aParams,{"Cliente Ate?"	    ,MV_PAR17})
    aAdd(aParams,{"Loja Ate?"		    ,MV_PAR18})

    oXML:SetFolder(1)
	oXML:SetFolderName("Parâmetros")		

	oXML:SetColSize({	"150",;
						"150"})

    oXML:AddRow("20",{	"Parâmetros selecionados"             ,;
                    ""									      },;
                    {oEstilo1							      ,;
                    oEstilo1								  })

	oXML:SetMerge(,1,,1)

	oXML:AddRow("20",{	"Parâmetro"                             ,;
						"Conteúdo"							    },;
                        {oEstilo2							    ,;
                        oEstilo2								})        

    For nX:= 1 To Len(aParams)                                        
        oXML:AddRow("20",{	aParams[nX][1]                      ,;
                            aParams[nX][2]						},;
                            {oEstilo3							,;
                            oEstilo3						    })                
    Next nX


Return()

/*
Caio Pereira
19/02/26
Funcao que efetua a impressao do relatorio
*/
Static Function DPRIMPREG1()

    Local nCount      := 0
    Local nAtual      := 0
    Local oStyle      := Nil
    
    TRB1->(DbGoTop())
    Count To nCount    
    ProcRegua(nCount)
    TRB1->(DbGoTop())

    oXML:SetFolder(2)
	oXML:SetFolderName("Acompanhamento Comercial")		

	oXML:SetColSize({	"150",;
						"150",;
						"150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
						"150",;
						"150",;
						"150",;
                        "150",;
						"150",;
                        "150",;
                        "150",;
						"150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
						"150",;
						"150",;
						"150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;
                        "150",;                        
                        "150",;
                        "150",;
                        "150",;
						"150"})
	
    oXML:AddRow("20",{	"Relatório de Acompanhamento Vendas"  ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      ,;
                    ""									      },;
                    {oEstilo1							      ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  ,;
                    oEstilo1								  })

	oXML:SetMerge(,1,,70)

	oXML:AddRow("20",{	"Order Owner"                           ,;
                        "Filial"                                ,;
						"Pedido"							    ,;
                        "Pedido Cliente"					    ,;
                        "Item Cliente"					        ,;
                        "Protocolo"					            ,;
                        "Aprovado A/C"							,;
                        "Log A/C"							    ,;
						"Cliente"							    ,;
						"Loja"									,;
						"Nome"							        ,;
						"CNPJ"								    ,;
                        "Mun/Est"								,;
						"Tipo de Pedido"						,;
                        "Vendedor"                              ,;
                        "Item"                                  ,;
                        "Produto"                               ,;
                        "Produto Cliente"                       ,;
                        "Tipo"                                  ,;
                        "Descrição"                             ,;
                        "Qtde"                                  ,;
                        "Saldo"                                 ,;
                        "Preço"                                 ,;
                        "Total"                                 ,;
                        "CFOP"                                  ,;
                        "TES"                                   ,;
						"Emissão"								,;
                        "Ordem de Produção | SC"			    ,;
                        "Data Programação Produção | SC"	    ,;
                        "Data Previsão fim Produção | SC"	    ,;
                        "Início Produção | SC"					,;
                        "Fim Produção | SC"						,;
                        "Qtde Total OP | SC"				    ,;
                        "Qtde Produzida | SC"				    ,;
                        "Ordem Separação"                       ,;
                        "Data início"                           ,;
                        "Data Fim"                              ,;
                        "Ordem Conferência"                     ,;
                        "Data início"                           ,;
                        "Data Fim"                              ,;                                                
                        "Previsão Faturamento"				    ,;
                        "Data Mínima Cliente"				    ,;
						"Data Faturamento"						,;
						"Nota Fiscal"							,;
						"Série"									,; 
                        "Qtde Faturada"					        ,; 
                        "Valor Faturado"					    ,; 
                        "Lote Faturamento"					    ,; 
                        "Tipo de Frete"                         ,;
                        "Data Expedição"                        ,;
                        "Transportadora"                        ,;
                        "Tracking/CT-e"                         ,;
                        "Entrega Prevista"                      ,;
                        "Entrega Real"                          ,;
                        "Status Atual"                          ,;
                        "SLA Faturamento (H)"                   ,;
                        "SLA Expedição (H)"                     ,;
                        "SLA Produção (D)"                      ,;
                        "Risco"                                 ,;
                        "Atraso (0/1)"                          ,;
                        "Causa Atraso"                          ,;
                        "Descrição da Ocorrência"               ,;
                        "Última Atualização ao Cliente"         ,;
                        "Canal"                                 ,;
                        "Próxima Atualização Prevista"          ,;
                        "Encerrado (0/1)"                       ,;
                        "Pendências"                            ,;
                        "Observações"                           ,;
                        "Dias desde Pedido"                     ,;
                        "Dias até Entrega Prevista"             ,;
                        "FNC"                                   },;
                        {oEstilo2							    ,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2								,;
                        oEstilo2                                ,;
                        oEstilo2                                })


    While TRB1->(!Eof())

        nAtual++
        IncProc("Analisando registro " + cValToChar(nAtual) + " de " + cValToChar(nCount) + "...")    

        oStyle:=Nil

        If Alltrim(TRB1->RISCO) == "AMARELO"
            oStyle:= oEstilo8 
        ElseIf Alltrim(TRB1->RISCO) == "BRANCO"            
            oStyle:= oEstilo9
        ElseIf Alltrim(TRB1->RISCO) == "VERDE"            
            oStyle:= oEstiloA            
        ElseIf Alltrim(TRB1->RISCO) == "VERMELHO"            
            oStyle:= oEstiloB                                
        Endif     

        oXML:AddRow("20",{	TRB1->RESPONSAVEL				                ,;
                            TRB1->FILIAL                                    ,;
                            TRB1->PEDIDO				                    ,;
                            TRB1->PEDIDO_CLIENTE				            ,;
                            TRB1->ITEM_CLIENTE				                ,;
                            TRB1->PROTOCOLO                                 ,;
                            TRB1->APROVADO				                    ,;
                            TRB1->LOG_APV	                                ,;
                            TRB1->CLIENTE                                   ,;
                            TRB1->LOJA			                            ,;
                            TRB1->NOME                                      ,;
							Transform(TRB1->CNPJ,"@R! NN.NNN.NNN/NNNN-99")	,;
                            TRB1->MUN_EST                                   ,;
							TRB1->TIPO_PV				                    ,;
                            TRB1->VENDEDOR                                  ,;
                            TRB1->ITEM                                      ,;
                            TRB1->PRODUTO                                   ,;
                            TRB1->PRODUTO_CLI                               ,;
                            TRB1->TIPO_PROD                                 ,;
                            TRB1->DESC_PROD                                 ,;
                            TRB1->QTDE_PV                                   ,;
                            TRB1->SALDO                                     ,;
                            TRB1->PRECO                                     ,;
                            TRB1->TOTAL                                     ,;
                            TRB1->CFOP                                      ,;
                            TRB1->TES                                       ,;
							STOD(TRB1->EMISSAO)				                ,;
                            TRB1->OP_SC				                        ,;
                            STOD(TRB1->DATA_PROG)				            ,;
                            STOD(TRB1->DATA_PREV_FIM)				        ,;
                            STOD(TRB1->DATA_INI)				            ,;
							STOD(TRB1->DATA_FIM)				            ,;
                            TRB1->QTDE_OP_SC				                ,;
                            TRB1->QTDE_PRODU				                ,;
                            TRB1->ORDEM_SEP				                    ,;
                            STOD(TRB1->DATA_SEP_INI)				        ,;
                            STOD(TRB1->DATA_SEP_FIM)				        ,;
                            TRB1->ORDEM_CONF				                ,;
                            STOD(TRB1->DATA_CONF_INI)				        ,;
                            STOD(TRB1->DATA_CONF_FIM)				        ,;
							STOD(TRB1->PREV_FAT)				            ,;
                            STOD(TRB1->DATA_MIN)				            ,;
                            STOD(TRB1->DATA_FAT)				            ,;
							TRB1->NOTA_FISCAL				                ,;
                            TRB1->SERIE				                        ,;
                            TRB1->QTDE_FAT				                    ,;
                            TRB1->TOTAL_FAT_CALC                            ,;
                            TRB1->LOTE_FAT				                    ,;
                            TRB1->TIPO_FRETE                                ,;
                            STOD(TRB1->DATA_EXP)				            ,;
                            TRB1->TRANSP				                    ,;
                            TRB1->CTE				                        ,;
                            STOD(TRB1->ENT_PREV)				            ,;
                            STOD(TRB1->ENT_REAL)				            ,;
                            TRB1->STATUS_ATUAL				                ,;
                            TRB1->SLA_FAT				                    ,;
                            TRB1->SLA_EXP				                    ,;
                            TRB1->SLA_PROD				                    ,;
                            ""				                                ,;
                            TRB1->ATRASO				                    ,;
                            TRB1->CAUSA				                        ,;
                            TRB1->DESC_OCO				                    ,;
                            TRB1->ATU_CLI				                    ,;
                            TRB1->CANAL				                        ,;
                            TRB1->PROX_ATU				                    ,;
                            TRB1->ENCERRADO				                    ,;
                            TRB1->PENDENCIAS				                ,;
                            TRB1->OBS				                        ,;
                            TRB1->DIAS_PED				                    ,;
							TRB1->DIAS_ENT_PREV				                ,;
                            TRB1->FNC                                      },;
                            {oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
							oEstilo3					                    ,;
							oEstilo3					                    ,;
							oEstilo3					                    ,;
                            oEstilo3					                    ,;
							oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo6					                    ,;
                            oEstilo6					                    ,;
                            oEstilo4					                    ,;
                            oEstilo4					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo5					                    ,;
							oEstilo3					                    ,;
							oEstilo5					                    ,;
                            oEstilo5					                    ,;
                            oEstilo5					                    ,;
							oEstilo5					                    ,;
                            oEstilo6					                    ,;
                            oEstilo6					                    ,;
                            oEstilo3					                    ,;
                            oEstilo5					                    ,;
                            oEstilo5					                    ,;
                            oEstilo3					                    ,;
                            oEstilo5					                    ,;
                            oEstilo5					                    ,;
                            oEstilo5					                    ,;                            
                            oEstilo5					                    ,;
                            oEstilo5                                        ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo6					                    ,;
                            oEstilo4					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo5					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo5					                    ,;
                            oEstilo5					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oStyle					                        ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    ,;
                            oEstilo3					                    })
                            
        TRB1->(DbSkip())                            
    EndDo                           
                            
Return()

/*
Caio Pereira
Cria estilos das celulas
19/02/26
*/
Static Function DPRMNTPROP()
    
    oEstilo1 := CellStyle():New("sEstilo1")
    oEstilo1:SetHAlign("Left")
    oEstilo1:SetFont("CALIBRI", 18, "#111827", .T.)
    oEstilo1:SetInterior("#FFFFFF", "Solid")
    oEstilo1:SetWrapText(.T.)
	oEstilo1:SetBorder("Top")
	oEstilo1:SetBorder("Bottom")
	oEstilo1:SetBorder("Left")
	oEstilo1:SetBorder("Right")
    
    oEstilo2 := CellStyle():New("sEstilo2")
    oEstilo2:SetHAlign("Left")
    oEstilo2:SetFont("CALIBRI", 11, "#111827", .T.)
    oEstilo2:SetInterior("#E5E7EB", "Solid")
    oEstilo2:SetWrapText(.T.)
    oEstilo2:SetBorder("Top")
	oEstilo2:SetBorder("Bottom")
	oEstilo2:SetBorder("Left")
	oEstilo2:SetBorder("Right")    

    oEstilo3 := CellStyle():New("sEstilo3")
    oEstilo3:SetHAlign("Left")
    oEstilo3:SetFont("CALIBRI", 10, "#1F2933", .F.)
    oEstilo3:SetInterior("#FFFFFF", "Solid")
    oEstilo3:SetWrapText(.T.)
	oEstilo3:SetBorder("Top")
	oEstilo3:SetBorder("Bottom")
	oEstilo3:SetBorder("Left")
	oEstilo3:SetBorder("Right")    

    oEstilo4 := CellStyle():New("sEstilo4")
    oEstilo4:SetHAlign("Right")
    oEstilo4:SetFont("CALIBRI", 10, "#1F2933", .F.)
    oEstilo4:SetInterior("#FFFFFF", "Solid")
    oEstilo4:SetWrapText(.F.)
	oEstilo4:SetBorder("Top")
	oEstilo4:SetBorder("Bottom")
	oEstilo4:SetBorder("Left")
	oEstilo4:SetBorder("Right")  
    oEstilo4:SetNumberFormat("_-&quot;R$&quot;\ * #,##0.00_-;\-&quot;R$&quot;\ * #,##0.00_-;_-&quot;R$&quot;\ * &quot;-&quot;??_-;_-@_-")

    oEstilo5 := CellStyle():New("sEstilo5")
    oEstilo5:SetHAlign("Left")
    oEstilo5:SetFont("CALIBRI", 10, "#1F2933", .F.)
    oEstilo5:SetInterior("#FFFFFF", "Solid")
    oEstilo5:SetWrapText(.F.)
	oEstilo5:SetBorder("Top")
	oEstilo5:SetBorder("Bottom")
	oEstilo5:SetBorder("Left")
	oEstilo5:SetBorder("Right")  
    oEstilo5:SetNumberFormat("Short Date")

    oEstilo6 := CellStyle():New("sEstilo6")
    oEstilo6:SetHAlign("Right")
    oEstilo6:SetFont("CALIBRI", 10, "#1F2933", .F.)
    oEstilo6:SetInterior("#FFFFFF", "Solid")
    oEstilo6:SetWrapText(.F.)
	oEstilo6:SetBorder("Top")
	oEstilo6:SetBorder("Bottom")
	oEstilo6:SetBorder("Left")
	oEstilo6:SetBorder("Right")  
    oEstilo6:SetNumberFormat("#,##0.00")

    oEstilo7 := CellStyle():New("sEstilo7")
    oEstilo7:SetHAlign("Right")
    oEstilo7:SetFont("CALIBRI", 10, "#1F2933", .F.)
    oEstilo7:SetInterior("#FFFFFF", "Solid")
    oEstilo7:SetWrapText(.F.)
	oEstilo7:SetBorder("Top")
	oEstilo7:SetBorder("Bottom")
	oEstilo7:SetBorder("Left")
	oEstilo7:SetBorder("Right")    

    oEstilo8 := CellStyle():New("sEstilo8")
    oEstilo8:SetHAlign("Left")
    oEstilo8:SetFont("CALIBRI", 10, "#92400E", .T.)
    oEstilo8:SetInterior("#FEF3C7", "Solid")
    oEstilo8:SetWrapText(.T.)
	oEstilo8:SetBorder("Top")
	oEstilo8:SetBorder("Bottom")
	oEstilo8:SetBorder("Left")
	oEstilo8:SetBorder("Right")    

    oEstilo9 := CellStyle():New("sEstilo9")
    oEstilo9:SetHAlign("Left")
    oEstilo9:SetFont("CALIBRI", 10, "#374151", .F.)
    oEstilo9:SetInterior("#FFFFFF", "Solid")
    oEstilo9:SetWrapText(.T.)
	oEstilo9:SetBorder("Top")
	oEstilo9:SetBorder("Bottom")
	oEstilo9:SetBorder("Left")
	oEstilo9:SetBorder("Right")    

    oEstiloA := CellStyle():New("sEstiloA")
    oEstiloA:SetHAlign("Left")
    oEstiloA:SetFont("CALIBRI", 10, "#065F46", .T.)
    oEstiloA:SetInterior("#D1FAE5", "Solid")
    oEstiloA:SetWrapText(.T.)
	oEstiloA:SetBorder("Top")
	oEstiloA:SetBorder("Bottom")
	oEstiloA:SetBorder("Left")
	oEstiloA:SetBorder("Right")    

    oEstiloB := CellStyle():New("sEstiloB")
    oEstiloB:SetHAlign("Left")
    oEstiloB:SetFont("CALIBRI", 10, "#991B1B", .T.)
    oEstiloB:SetInterior("#FEE2E2", "Solid")
    oEstiloB:SetWrapText(.T.)
	oEstiloB:SetBorder("Top")
	oEstiloB:SetBorder("Bottom")
	oEstiloB:SetBorder("Left")
	oEstiloB:SetBorder("Right")                

Return()

/*
Caio Pereira
Funcao que cria grupo de perguntas
19/02/26
*/
Static Function DPRCRIASX1(cPerg)

    U_DPRSX1(cPerg,"01","Filial De?"		    ,""		,""		,"mv_ch1","C",02 ,0,0,"G","","SM0"  ,"","","mv_par01",,,,,,,,,,,,,,,,,{}	,{},{})
    U_DPRSX1(cPerg,"02","Filial Ate?"		    ,""		,""		,"mv_ch2","C",02 ,0,0,"G","","SM0"  ,"","","mv_par02",,,,,,,,,,,,,,,,,{}	,{},{})    
    U_DPRSX1(cPerg,"03","Pedido De?"		    ,""		,""		,"mv_ch3","C",06 ,0,0,"G","","SC5"  ,"","","mv_par03",,,,,,,,,,,,,,,,,{}	,{},{})
    U_DPRSX1(cPerg,"04","Pedido Ate?"		    ,""		,""		,"mv_ch4","C",06 ,0,0,"G","","SC5"  ,"","","mv_par04",,,,,,,,,,,,,,,,,{}	,{},{})
	U_DPRSX1(cPerg,"05","Emissão De ?"		    ,""		,""		,"mv_ch5","D",08 ,0,0,"G","",""   	,"","","mv_par05",,,,,,,,,,,,,,,,,{}	,{},{})
	U_DPRSX1(cPerg,"06","Emissão Ate ?"	        ,""		,""		,"mv_ch6","D",08 ,0,0,"G","",""   	,"","","mv_par06",,,,,,,,,,,,,,,,,{}	,{},{})
    U_DPRSX1(cPerg,"07","Vendedor De?"		    ,""		,""		,"mv_ch7","C",06 ,0,0,"G","","SA3"  ,"","","mv_par07",,,,,,,,,,,,,,,,,{}	,{},{})
    U_DPRSX1(cPerg,"08","Vendedor Ate?"		    ,""		,""		,"mv_ch8","C",06 ,0,0,"G","","SA3"  ,"","","mv_par08",,,,,,,,,,,,,,,,,{}	,{},{})
    U_DPRSX1(cPerg,"09","Produto De?"		    ,""		,""		,"mv_ch9","C",15 ,0,0,"G","","SB1"  ,"","","mv_par09",,,,,,,,,,,,,,,,,{}	,{},{})
    U_DPRSX1(cPerg,"10","Produto Ate?"		    ,""		,""		,"mv_cha","C",15 ,0,0,"G","","SB1"  ,"","","mv_par10",,,,,,,,,,,,,,,,,{}	,{},{})
	U_DPRSX1(cPerg,"11","Entrega De ?"		    ,""		,""		,"mv_chb","D",08 ,0,0,"G","",""   	,"","","mv_par11",,,,,,,,,,,,,,,,,{}	,{},{})
	U_DPRSX1(cPerg,"12","Entrega Ate ?"	        ,""		,""		,"mv_chc","D",08 ,0,0,"G","",""   	,"","","mv_par12",,,,,,,,,,,,,,,,,{}	,{},{})        
    U_DPRSX1(cPerg,"13","Responsável De ?"		,""		,""		,"mv_chd","C",06 ,0,0,"G","","USR"  ,"","","mv_par13",,,,,,,,,,,,,,,,,{}	,{},{})
	U_DPRSX1(cPerg,"14","Responsável Ate ?"	    ,""		,""		,"mv_che","C",06 ,0,0,"G","","USR"  ,"","","mv_par14",,,,,,,,,,,,,,,,,{}	,{},{})        
    U_DPRSX1(cPerg,"15","Cliente De?"		    ,""		,""		,"mv_chf","C",06 ,0,0,"G","","SA1"  ,"","","mv_par15",,,,,,,,,,,,,,,,,{}	,{},{})
    U_DPRSX1(cPerg,"16","Loja De?"		        ,""		,""		,"mv_chg","C",02 ,0,0,"G","",""     ,"","","mv_par16",,,,,,,,,,,,,,,,,{}	,{},{})
    U_DPRSX1(cPerg,"17","Cliente Ate?"		    ,""		,""		,"mv_chh","C",06 ,0,0,"G","","SA1"  ,"","","mv_par17",,,,,,,,,,,,,,,,,{}	,{},{})
    U_DPRSX1(cPerg,"18","Loja Ate?"		        ,""		,""		,"mv_chi","C",02 ,0,0,"G","",""     ,"","","mv_par18",,,,,,,,,,,,,,,,,{}	,{},{})        
	
Return()
