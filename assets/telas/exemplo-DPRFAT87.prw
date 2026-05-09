#Include "Protheus.Ch"
#include "Topconn.ch"

Static NATGETDAD1 := 1
Static NATGETDAD2 := 1


/*----------------------------------------------------
Caio Pereira
24/10/22
Rotina de liberação de analise critica de pedidos de
venda.
----------------------------------------------------*/
User Function DPRFAT87() 

	Local cUserLibAnl	:= ""

	Private aHeader1	:= {}
	Private aHeader2	:= {}
	Private aCols1		:= {}
	Private aCols2		:= {}

	Private oGet0		:= Nil
	Private oGet1		:= Nil
	Private oFolder		:= Nil
	Private oDlgPR		:= Nil

    If Empty(FunName())
        RpcSetType(3)
        RpcSetEnv("01","06")
		SC5->(DbSetOrder(1))
		SC5->(DbSeek( xFilial("SC5") + "000760"))
    EndIf	

	cUserLibAnl	:= Alltrim(GetMv("DP_USLB872",,"000360|000519|000654|000663|000000"))

	If !Alltrim(__cUserID) $ cUserLibAnl
		FWAlertError("Usuário sem autorização para utilizar essa rotina, verifique.", "DPR Telecomunicações")        
		Return()
	Endif	
	
	If Empty(SC5->C5_LIBEROK) .And. Empty(SC5->C5_NOTA) .And. Empty(SC5->C5_BLQ)
		If SC5->C5_XANCRT == "1"
			FWAlertError("Pedido já encontra-se liberado pela analise crítica, verifique.", "DPR Telecomunicações")        
			Return()
		ElseIf SC5->C5_XANCRT == "2"
			FWAlertError("Pedido já encontra-se reprovado pela analise crítica, verifique.", "DPR Telecomunicações")        
			Return()		
		Endif
	Else
		FWAlertError("Pedido não pode ser manipulado, verifique.", "DPR Telecomunicações")        
		Return()
	EndIf		

	DPRCRIATELA()

Return()

/*----------------------------------------------------
Caio Pereira
24/10/22
Cria interface de analise critica
----------------------------------------------------*/
Static Function DPRCRIATELA()

	Local aSize		:= MsAdvSize()
	Local oFwLayer0	:= Nil 
	Local oMsMGet	:= Nil

	Local nFreeze	:= 0
	Local nMax		:= 999
	Local cLinOk	:= "AllwaysTrue"
	Local cTudoOk	:= ""
	Local cIniCpos	:= "+ZZ0_ITEM"
	Local cFieldOk	:= "AllwaysTrue"
	Local cSuperDel := ""
	Local cDelOk	:= "AllwaysTrue"
	Local aAlterGda := {} 

	Local nFreeze1	:= 0
	Local nMax1		:= 999
	Local cLinOk1	:= "AllwaysTrue"
	Local cTudoOk1	:= ""
	Local cIniCpos1	:= ""
	Local cFieldOk1	:= "AllwaysTrue"
	Local cSuperDel1:= ""
	Local cDelOk1	:= "AllwaysTrue"
	Local aAlterGda1:= {} 	

	Local oFonte2     := TFont():New("Arial",,25,,.T.,,,,.F.,.F.)

	LjMsgRun("Por favor aguarde, carregando itens do pedido de venda..."	,, {|| DPRCARPV() })

	Define MsDialog oDlgPR From 000,000 To aSize[6],aSize[5] Title "DPR - Telecomunicações" Pixel Of oDlgPR

		oFwLayer0 := FWLayer():New()
		oFwLayer0:Init(oDlgPR,.F.)

        oFwLayer0:addLine("Lin0",022,.T.)
		oFwLayer0:addCollumn("Col0",088,.T.,"Lin0")
		oFwLayer0:addCollumn("Col1",012,.T.,"Lin0")
		oFwLayer0:addWindow("Col0","Win0","Análise Crítica de Pedido",100,.F.,.F.,,"Lin0")
		oFwLayer0:addWindow("Col1","Win0","",100,.F.,.F.,,"Lin0")

        oFwLayer0:addLine("Lin00",043,.T.)
		oFwLayer0:addCollumn("Col00",100,.F.,"Lin00")
		oFwLayer0:addWindow("Col00","Win00","Pedido",100,.F.,.T.,,"Lin00")
		
		oFwLayer0:addLine("Lin01",035,.T.)
		oFwLayer0:addCollumn("Col00",100,.T.,"Lin01")
		oFwLayer0:addWindow("Col00","Win00","Produtos",100,.F.,.T.,,"Lin01")
		
		oPanel2:= oFwLayer0:GetWinPanel("Col00","Win00","Lin00")		
        oPanel0:= oFwLayer0:GetWinPanel("Col00","Win00","Lin01")
		oPanel4:= oFwLayer0:GetWinPanel("Col0","Win0","Lin0")
		oPanel5:= oFwLayer0:GetWinPanel("Col1","Win0","Lin0")

		oBmpFoto := TBitmap():New(001,001,015,040, /*cResName*/, /*cBmpFile*/, /*lNoBorder*/, oPanel5, /*bLClicked*/, /*bRClicked*/, /*lScroll*/, /*lStretch*/, /*oCursor*/, /*uParam14*/, /*uParam15*/, /*bWhen*/, .T., /*bValid*/)
		oBmpFoto:Align := CONTROL_ALIGN_ALLCLIENT
		oBmpFoto:lStretch := .T.
		oBmpFoto:Load(,"\dprfat87\logo_DPR_Fontes.jpg")
		oBmpFoto:Refresh()		

		oScr1 := TScrollBox():New(oPanel2,000,000,000,000,.T.,.T.,.T.)
        oScr1:Align := CONTROL_ALIGN_ALLCLIENT

		oScr2 := TScrollBox():New(oPanel0,000,000,000,000,.T.,.T.,.T.)
        oScr2:Align := CONTROL_ALIGN_ALLCLIENT		

		oFolder 		:= TFolder():New(0,0,{"Conferência","Pedido de Venda"},,oScr1,,,,.T.,.F.,,)
		oFolder:Align	:= CONTROL_ALIGN_ALLCLIENT

		@ 005, 120 SAY oSay01 PROMPT "Esta rotina tem como objetivo realizar a análise crítica do pedido de venda "+SC5->C5_NUM+" - "+Capital(Alltrim(Posicione("SA1",1,xFilial("SA1")+SC5->C5_CLIENTE+SC5->C5_LOJACLI,"A1_NREDUZ"))) SIZE 0600, 050 OF oPanel4 COLORS Rgb(0,14,145) FONT oFonte2 PIXEL

		oButton2 := TButton():New(005, 10," Aprovar "     	,oPanel4,{|| DPRPROCOK() },040,012,,,.F.,.T.,.F.,,.F.,,,.F. )
	
		oButton3 := TButton():New(005, 60," Reprovar "    	,oPanel4,{|| DPRPROCRV(),oDlgPR:End() },040,012,,,.F.,.T.,.F.,,.F.,,,.F. )

		oButton4 := TButton():New(025, 10," Conhecimento "	,oPanel4,{|| MsDocument('SC5',SC5->(RecNo()),4) },040,012,,,.F.,.T.,.F.,,.F.,,,.F. )

		oButton5 := TButton():New(025, 60," Log Análise "	,oPanel4,{|| U_DPRFATA5() },040,012,,,.F.,.T.,.F.,,.F.,,,.F. )

		oGet0 := MsNewGetDados():New(0,0,0,0,2,cLinOk,cTudoOk,cIniCpos,aAlterGda,nFreeze,nMax,cFieldOk,cSuperDel,cDelOk,oFolder:aDialogs[1],aHeader1,aCols1)
		oGet0:oBrowse:Align			:= CONTROL_ALIGN_ALLCLIENT
		oGet0:oBrowse:bChange		:= {|| NATGETDAD1 := oGet0:oBrowse:nAt, oGet0:oBrowse:Refresh()}
		oGet0:oBrowse:bLDblClick	:= {|| DPRCLICK(1,oGet0) }
		oGet0:oBrowse:SetBlkBackColor({||DPRCORGD(1,oGet0)}) 	//Fundo
		oGet0:oBrowse:SetBlkColor({||DPRCORGD(3,oGet0)})   		//Fonte   

		RegToMemory("SC5", .F.)

		oMsMGet:= MsMget():New("SC5",0,2,,,,,,,,,.T.,,oFolder:aDialogs[2],,.T.,.T.,,.F.,,,,,.T.)
		oMsMGet:oBox:Align:= CONTROL_ALIGN_ALLCLIENT		
		
		oGet1 := MsNewGetDados():New(0,0,0,0,2,cLinOk1,cTudoOk1,cIniCpos1,aAlterGda1,nFreeze1,nMax1,cFieldOk1,cSuperDel1,cDelOk1,oScr2,aHeader2,aCols2)
		oGet1:oBrowse:Align			:= CONTROL_ALIGN_ALLCLIENT
		oGet1:oBrowse:bChange		:= {|| NATGETDAD2 := oGet1:oBrowse:nAt, oGet1:oBrowse:Refresh()}
		oGet1:oBrowse:bLDblClick	:= {|| DPRCLICK(2,oGet1) }
		oGet1:oBrowse:SetBlkBackColor({||DPRCORGD(2,oGet1)}) 	//Fundo
		oGet1:oBrowse:SetBlkColor({||DPRCORGD(4,oGet1)})   		//Fonte   
		
	Activate MsDialog oDlgPR Centered

Return()

/*----------------------------------------------------
Caio Pereira
24/10/22
Aprova analise critica
----------------------------------------------------*/
Static Function DPRPROCOK()

	Local cObs 		:= ""
	Local lRetVld	:= Nil
	Local cStatusLog:= ""

	Local nPosOkCred:= Ascan(oGet0:AHEADER,{|x| x[2] == "TRB_CONTE"	})	

	LjMsgRun("Por favor aguarde, validando informações do pedido de venda..."	,, {|| lRetVld:= DPRVALID() })
	
	If lRetVld
		Return()
	EndIf

	If !FWAlertYesNo("Tem certeza que deseja aprovar?", "Aprovação")
		Return()
	EndIf

	Begin Transaction
		RecLock("SC5",.F.)
			SC5->C5_XANCRT  := "1"
			SC5->C5_XUSRCRT := __cUserID+" | "+cUserName+" | "+"Data - "+DTOC(DDATABASE)+" | Hora: "+Left(Time(),5)            
			SC5->C5_XREPANL := ""
            SC5->C5_XMOTREP := ""
			SC5->C5_COMIS1  := 0
			SC5->C5_COMIS2  := 0
			SC5->C5_COMIS3  := 0
			SC5->C5_COMIS4  := 0
			SC5->C5_COMIS5  := 0
		SC5->(MsUnLock())

		LjMsgRun("Por favor aguarde, liberando pedido de venda..."	,, {|| DPRLIBPED() })

		If Left(Alltrim(oGet0:aCols[1][nPosOkCred]),2)	== "00"
			cStatusLog:= "Aprovado"
			U_DPRFATA6(SC5->C5_NUM,.T.)
		Else
			cStatusLog:= "Aprovado/Restrição"
			RecLock("SC5",.F.)
				SC5->C5_XANCRT  := "3"
			SC5->(MsUnLock())
			
			//Envia e-mail para crédito
			If Select("TRB4") > 0
				TRB4->(DbCloseArea())
			Endif

			BeginSql Alias "TRB4"
				SELECT SUM(C6_VALOR) C6_VALOR FROM %Table:SC6% SC6
				WHERE C6_FILIAL = %Exp:SC5->C5_FILIAL%
				AND C6_NUM 		= %Exp:SC5->C5_NUM%
				AND SC6.%NotDel%
			EndSql

			DPRMAILCR(SC5->C5_CLIENTE,SC5->C5_LOJACLI,TRB4->C6_VALOR,SC5->C5_MOEDA,SC5->C5_CONDPAG,If(SC5->C5_MOEDA==1,"Real","Dólar"))
		Endif		

		cObs := U_DPR87Z20(cStatusLog)

		U_DPRENV87(cObs,cStatusLog)

		U_DPR87MPRT(cObs,cStatusLog)

		If SC5->C5_CONDPAG == GetMv("DP_XCONDPG",,"001")
			LjMsgRun("Por favor aguarde, gerando titulo financeiro..."	,, {|| DPRGERFIN() })
			LjMsgRun("Por favor aguarde, gerando worflow financeiro..."	,, {|| DPRFINWF() })
		Endif		

	End Transaction		
	
	FWAlertSuccess("Pedido aprovado com sucesso.", "DPR Telecomunicações")

	oDlgPR:End()

Return()

/*----------------------------------------------------
Caio Pereira
24/10/22
Gera Ra no financeiro para pagto a vista
----------------------------------------------------*/
Static Function DPRGERFIN()

	Local aVetSE1 := {}

	If Select("TRB1") > 0
		TRB1->(DbCloseArea())
	Endif

	BeginSql Alias "TRB1"
		SELECT SUM(C6_VALOR) C6_VALOR, MAX(C6_ENTREG) C6_ENTREG FROM %Table:SC6% SC6
		WHERE C6_FILIAL 	= %Exp:SC5->C5_FILIAL%
		AND C6_NUM 			= %Exp:SC5->C5_NUM%
		AND SC6.%NotDel%
	EndSql

	aAdd(aVetSE1, {"E1_FILIAL"	,FWxFilial("SE1")				,Nil})
	aAdd(aVetSE1, {"E1_NUM"		,"PED"+Alltrim(SC5->C5_NUM)		,Nil})
	aAdd(aVetSE1, {"E1_PREFIXO"	,""								,Nil})
	aAdd(aVetSE1, {"E1_PARCELA"	,""								,Nil})
	aAdd(aVetSE1, {"E1_TIPO"	,"RA"							,Nil})
	aAdd(aVetSE1, {"E1_NATUREZ"	,"2.07.00002"					,Nil})
	aAdd(aVetSE1, {"E1_CLIENTE"	,SC5->C5_CLIENTE				,Nil})
	aAdd(aVetSE1, {"E1_LOJA"	,SC5->C5_LOJACLI				,Nil})
	aAdd(aVetSE1, {"E1_EMISSAO"	,DDATABASE						,Nil})
	aAdd(aVetSE1, {"E1_VENCTO"	,DDATABASE+30					,Nil})
	aAdd(aVetSE1, {"E1_VENCREA"	,DataValida(DDATABASE+30)		,Nil})
	aAdd(aVetSE1, {"E1_VALOR"	,TRB1->C6_VALOR					,Nil})
	aAdd(aVetSE1, {"E1_HIST"	,"Recebimento antecipado "+DTOC(STOD(TRB1->C6_ENTREG))	,Nil})
	aAdd(aVetSE1, {"E1_MOEDA"	,1								,Nil})
	aAdd(aVetSE1, {"E1_PORTADO"	,"341"                   		,Nil})
	aAdd(aVetSE1, {"E1_AGEDEP"	,"6485"                 		,Nil})
	aAdd(aVetSE1, {"E1_CONTA"  	,"01569-4"                     	,Nil})	
	
	lMsErroAuto := .F.
	MSExecAuto({|x,y| FINA040(x,y)}, aVetSE1, 3)
	
	If lMsErroAuto
		MostraErro()
	EndIf
	

Return()

/*----------------------------------------------------
Caio Pereira
24/10/22
Envia workflow no financeiro
----------------------------------------------------*/
Static Function DPRFINWF()

	Local cHtml			:= ""

	Local cAnexo		:= ""
	Local cTo			:= GetMv("DP_FIN871",,"bruna.santana@dpr.com.br;nycolas.goncalves@dpr.com.br;eli.paiva@dpr.com.br")
	Local cTitulo		:= "Notificação - DPR Telecomunicações - Inclusão de RA do pedido de Venda: "+SC5->C5_NUM
	
	cHtml+='	<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN">
	cHtml+='	<html>
	cHtml+='	<head>
	cHtml+='	<meta content="text/html; charset=ISO-8859-1"
	cHtml+='	http-equiv="content-type">
	cHtml+='	<title>Modelo</title>
	cHtml+='	</head>
	cHtml+='	<body>
	cHtml+='	<table style="text-align: left; width: 100%; font-family: Arial;"
	cHtml+='	border="0" cellpadding="0" cellspacing="0">
	cHtml+='	<tbody>
	cHtml+='	<tr>
	cHtml+='	<td style="width: 876px; text-align: center;"><span
	cHtml+='	style="color: rgb(34, 34, 34); font-size: 18.432px; font-style: normal; font-weight: 700; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; background-color: rgb(255, 255, 255); display: inline ! important; float: none;">Informativo
	cHtml+='	Financeiro - Exclusivo<span>&nbsp;</span></span><span
	cHtml+='	style="font-size: 18.432px; font-style: normal; font-weight: 700; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; color: rgb(51, 51, 255);">DPR
	cHtml+='	TELECOMUNICA&Ccedil;&Otilde;ES</span></td>
	cHtml+='	</tr>
	cHtml+='	</tbody>
	cHtml+='	</table>
	cHtml+='	<br>
	cHtml+='	<hr style="width: 100%; height: 2px;"><br>
	cHtml+='	<table
	cHtml+='	style="width: 100%; text-align: left; margin-left: auto; margin-right: 0px; font-family: Tahoma;"
	cHtml+='	border="0" cellpadding="0" cellspacing="0">
	cHtml+='	<tbody>
	cHtml+='	<tr>
	cHtml+='	<td style="width: 100%;">
	cHtml+='	<div style="text-align: left;"> </div>
	cHtml+='	<div style="text-align: center;">
	cHtml+='	<div style="text-align: left;"><big><big><big>Inclus&atilde;o
	cHtml+='	de RA no sistema referente ao pedido de venda : '+SC5->C5_NUM+' - '+Capital(Alltrim(Posicione("SA1",1,xFilial("SA1")+SC5->C5_CLIENTE+SC5->C5_LOJACLI,"A1_NREDUZ")))+'</big></big></big></div>
	cHtml+='	<div style="font-weight: bold; text-align: left;"><small><span
	cHtml+='	style="text-decoration: underline;"></span></small></div>
	cHtml+='	</div>
	cHtml+='	<div style="text-align: center;"> </div>
	cHtml+='	</td>
	cHtml+='	</tr>
	cHtml+='	</tbody>
	cHtml+='	</table>
	cHtml+='	<big><br>
	cHtml+='	</big>
	cHtml+='	<div style="text-align: center;"><br>
	cHtml+='	<span
	cHtml+='	style="font-style: normal; font-weight: 400; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; color: rgb(0, 0, 0); font-size: 10.8333px; line-height: normal; float: none; background-color: rgb(255, 255, 255); font-family: Arial; display: inline ! important;"><br>
	cHtml+='	E-mail
	cHtml+='	enviado automaticamente pelo ERP TOTVS Microsiga Protheus - DPR</span><br
	cHtml+='	style="font-style: normal; font-weight: 400; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; color: rgb(0, 0, 0); font-size: 10.8333px; line-height: normal; background-color: rgb(255, 255, 255); font-family: Arial;">
	cHtml+='	<font
	cHtml+='	style="font-style: normal; font-weight: 400; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; color: rgb(0, 0, 0); line-height: normal; background-color: rgb(255, 255, 255); font-family: Arial;"
	cHtml+='	face="Tahoma" size="2"><small><small>Importante:Essa&eacute;
	cHtml+='	umamensagem autom&aacute;tica. Por favor,n&atilde;o responda.</small></small></font><br>
	cHtml+='	</div>
	cHtml+='	</body>
	cHtml+='	</html>

	U_DPRXMAIL(cHtml,cAnexo,cTitulo+" - Data/Hora - "+DTOC(DATE())+" / "+Left(Time(),5),cTo)

Return()

/*----------------------------------------------------
Caio Pereira
24/10/22
Reprova analise critica
----------------------------------------------------*/
Static Function DPRPROCRV()

	Local cObs 	:= ""
	Local cPerg := Padr("DPRFA87",10)

	If !FWAlertYesNo("Tem certeza que deseja reprovar?", "Reprovar")
		Return()
	EndIf	

    U_DPRSX1(cPerg,"01","Motivo?"	,""		,""		,"mv_ch1","C",6,0,0,"G","" ,"REPPED","",""	,"mv_par01",,,,,,,,,,,,,,,,,{}	,{},{})

    While .T.
        If !Pergunte(cPerg,.T.)
            Loop
        Else
            RecLock("SC5",.F.)
                SC5->C5_XMOTREP  := MV_PAR01
            SC5->(MsUnLock())
            Exit            
        EndIf        
    EndDo        	

	cObs := U_DPR87Z20("Reprovado")

	Begin Transaction
		RecLock("SC5",.F.)
			SC5->C5_XANCRT  := "2"
			SC5->C5_XREPANL := __cUserID+" | "+cUserName+" | "+"Data - "+DTOC(DDATABASE)+" | Hora: "+Left(Time(),5)            
			SC5->C5_XUSRCRT := ""
			SC5->C5_XLOGEA	:= ""
			SC5->C5_COMIS1  := 0
			SC5->C5_COMIS2  := 0
			SC5->C5_COMIS3  := 0
			SC5->C5_COMIS4  := 0
			SC5->C5_COMIS5  := 0		
		SC5->(MsUnLock())
		
		U_DPRENV87(cObs,"Reprovado")

		U_DPR87MPRT(cObs,"Reprovado")
	End Transaction		

	FWAlertSuccess("Pedido reprovado com sucesso.", "DPR Telecomunicações")

Return()

/*----------------------------------------------------
Caio Pereira
24/10/22
Valida se esta tudo ok para aprovar
----------------------------------------------------*/
Static Function DPRVALID()

	Local nX			:= 0
	Local lErro			:= .F.
	Local nPosMarca0 	:= Ascan(oGet0:AHEADER,{|x| x[2] == "TRB_BMP"	})	

	Local nPosMarca1 	:= Ascan(oGet1:AHEADER,{|x| x[2] == "TRB_BMP1"	})	
	Local nPosMarca2 	:= Ascan(oGet1:AHEADER,{|x| x[2] == "TRB_BMP2"	})	
	Local nPosMarca3 	:= Ascan(oGet1:AHEADER,{|x| x[2] == "TRB_BMP3"	})	
	Local nPosMarca4 	:= Ascan(oGet1:AHEADER,{|x| x[2] == "TRB_BMP4"	})	
	Local nPosMarca5 	:= Ascan(oGet1:AHEADER,{|x| x[2] == "TRB_BMP5"	})	
	Local nPosMarca6 	:= Ascan(oGet1:AHEADER,{|x| x[2] == "TRB_BMP6"	})	
	Local nPosMarca7 	:= Ascan(oGet1:AHEADER,{|x| x[2] == "TRB_BMP7"	})	
	Local nPosMarca8 	:= Ascan(oGet1:AHEADER,{|x| x[2] == "TRB_BMP8"	})	
	Local nPosMarca9 	:= Ascan(oGet1:AHEADER,{|x| x[2] == "TRB_BMP9"	})	
	Local nPosMarcaA 	:= Ascan(oGet1:AHEADER,{|x| x[2] == "TRB_BMPA"	})	
	Local nPosMarcaB 	:= Ascan(oGet1:AHEADER,{|x| x[2] == "TRB_BMPB"	})	
	Local nPosMarcaC 	:= Ascan(oGet1:AHEADER,{|x| x[2] == "TRB_BMPC"	})	
	Local nPosMarcaD 	:= Ascan(oGet1:AHEADER,{|x| x[2] == "TRB_BMPD"	})	

	For nX:= 1 To Len(oGet0:aCols)
		
		If Alltrim(oGet0:aCols[nX][nPosMarca0])	== "QMT_NO"
			lErro:= .T.
		EndIf

		If lErro
			FWAlertError("Campo "+Alltrim(oGet0:aCols[nX][2])+" sem conferência no cabeçalho, verifique.", "DPR Telecomunicações")        
			Return(lErro)
		EndIf

	Next nX

	For nX:= 1 To Len(oGet1:aCols)
		
		If 	Alltrim(oGet1:aCols[nX][nPosMarca1])	== "QMT_NO" .Or.	;
			Alltrim(oGet1:aCols[nX][nPosMarca2])	== "QMT_NO" .Or.	;
			Alltrim(oGet1:aCols[nX][nPosMarca3])	== "QMT_NO" .Or.	;
			Alltrim(oGet1:aCols[nX][nPosMarca4])	== "QMT_NO" .Or.	;
			Alltrim(oGet1:aCols[nX][nPosMarca5])	== "QMT_NO" .Or.	;
			Alltrim(oGet1:aCols[nX][nPosMarca6])	== "QMT_NO" .Or.	;
			Alltrim(oGet1:aCols[nX][nPosMarca7])	== "QMT_NO" .Or.	;
			Alltrim(oGet1:aCols[nX][nPosMarca8])	== "QMT_NO" .Or.	;
			Alltrim(oGet1:aCols[nX][nPosMarca9])	== "QMT_NO" .Or.	;
			Alltrim(oGet1:aCols[nX][nPosMarcaA])	== "QMT_NO" .Or.	;
			Alltrim(oGet1:aCols[nX][nPosMarcaB])	== "QMT_NO" .Or.	;
			Alltrim(oGet1:aCols[nX][nPosMarcaC])	== "QMT_NO" .Or.	;
			Alltrim(oGet1:aCols[nX][nPosMarcaD])	== "QMT_NO"

			lErro:= .T.			
		EndIf

		If lErro
			FWAlertError("Existem campos sem conferência no item "+Alltrim(Str(nX))+", verifique.", "DPR Telecomunicações")        
			Return(lErro)
		EndIf					
		
	Next nX

Return(lErro)

/*----------------------------------------------------
Caio Pereira
24/10/22
Grava log de aprovação e reprovação
----------------------------------------------------*/
User Function DPR87Z20(cStatus)

	Local cSeq	:= "000000"
	Local cObs	:= ""

	Default cStatus	:= ""
	
	If FWAlertYesNo("Deseja informar alguma observação nesse processo?", "Observação")
		cObs	:= DPRINFO()
	EndIf	
	
	If Select("TRB1") > 0
		TRB1->(DbCloseArea())
	EndIf

	BeginSql Alias "TRB1"
		SELECT TOP 1 Z20_SEQ FROM %Table:Z20% Z20
		WHERE Z20_FILIAL 	= %xFilial:Z20%
		AND Z20_PEDIDO		= %Exp:SC5->C5_NUM%
		AND Z20.%NotDel%
		ORDER BY Z20_SEQ DESC
	EndSql

	If TRB1->(Eof())
		cSeq	:= Soma1(cSeq)
	Else		
		cSeq	:= Soma1(TRB1->Z20_SEQ)
	EndIf		

	RecLock("Z20",.T.)
		Z20->Z20_FILIAL		:= xFilial("Z20")
		Z20->Z20_PEDIDO		:= SC5->C5_NUM
		Z20->Z20_SEQ		:= cSeq
		Z20->Z20_OBS		:= cObs
		Z20->Z20_DATA		:= DDATABASE
		Z20->Z20_HORA		:= Left(Time(),5)
		Z20->Z20_USER		:= Capital(cUserName)
		Z20->Z20_STATUS		:= cStatus
	Z20->(MsUnLock())

Return(cObs)

/*----------------------------------------------------
Caio Pereira
24/10/22
Cria janela de observacao
----------------------------------------------------*/
Static Function DPRINFO()

	Local cObs		:= ""
	
	Local oObs		:= Nil
	Local oDlgObs	:= Nil
	
	Local nOpcao	:= 0
	
	Local oMonoAs	:= TFont():New( "Courier New", 6, 0 )

	DEFINE MSDIALOG oDlgObs FROM 05,10 TO 270,470 TITLE "Observação" PIXEL Style DS_MODALFRAME
		
		oDlgObs:lEscClose     := .F.
			
		cObs := MSMM(SUA->UA_CODCANC,TamSx3("UA_OBSCANC")[1])
			
		@ 03,04 To 129,228 LABEL "Informe uma observação para esse processo de análise." OF oDlgObs PIXEL
		@ 12,08 GET oObs VAR cObs OF oDlgObs MEMO SIZE 215,95 PIXEL Valid !Empty(cObs)

		oObs:oFont := oMonoAs
		
		DEFINE SBUTTON FROM 111,200 TYPE 1 ACTION (nOpcao := 1 .And. !Empty(cObs) ,oDlgObs:End()) ENABLE OF oDlgObs
		
	ACTIVATE MSDIALOG oDlgObs CENTER  
	
Return(cObs)


/*----------------------------------------------------
Caio Pereira
24/10/22
Define cores das linhas
----------------------------------------------------*/
Static Function DPRCORGD(nTipo,oGet)

	Local nRet  		:= CLR_WHITE
	Local nLinha		:= oGet:oBrowse:nAt  
	Local nPosMarca1 	:= 0
	Local nPosMarca2 	:= 0
	Local nPosMarca3 	:= 0
	Local nPosMarca4 	:= 0
	Local nPosMarca5 	:= 0
	Local nPosMarca6 	:= 0
	Local nPosMarca7 	:= 0
	Local nPosMarca8 	:= 0
	Local nPosMarca9 	:= 0
	Local nPosMarcaA 	:= 0
	Local nPosMarcaB 	:= 0
	Local nPosMarcaC 	:= 0
	Local nPosMarcaD 	:= 0
	Local nPosConteud	:= 0
	
	Default nTipo	:= 0
	
	If nTipo == 1
		nPosMarca1 		:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMP"	})	
		nPosConteud 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_CONTE"	})	

		If Alltrim(oGet:aCols[nLinha][nPosMarca1]) == "SIMULACAO"
			If Left(Alltrim(oGet:aCols[nLinha][nPosConteud]),2) == "00"
				nRet := rgb(161,251,142)
			Else
				nRet := rgb(251, 142, 142)
			Endif											
		Else					
			If Alltrim(oGet:aCols[nLinha][nPosMarca1]) == "QMT_OK"
				nRet := rgb(161,251,142)
			ElseIf nLinha == NATGETDAD1
				nRet := rgb(255,254,145)
			Else
				nRet := rgb(255,255,255)
			Endif
		Endif

	ElseIf nTipo == 2		

		nPosMarca1 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMP1"	})	
		nPosMarca2 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMP2"	})	
		nPosMarca3 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMP3"	})	
		nPosMarca4 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMP4"	})	
		nPosMarca5 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMP5"	})	
		nPosMarca6 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMP6"	})	
		nPosMarca7 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMP7"	})	
		nPosMarca8 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMP8"	})	
		nPosMarca9 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMP9"	})	
		nPosMarcaA 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMPA"	})	
		nPosMarcaB 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMPB"	})	
		nPosMarcaC 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMPC"	})	
		nPosMarcaD 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMPD"	})	

		If 	Alltrim(oGet:aCols[nLinha][nPosMarca1]) == "QMT_OK" .And.	;
			Alltrim(oGet:aCols[nLinha][nPosMarca2]) == "QMT_OK" .And.	;
			Alltrim(oGet:aCols[nLinha][nPosMarca3]) == "QMT_OK" .And.	;
			Alltrim(oGet:aCols[nLinha][nPosMarca4]) == "QMT_OK" .And.	;
			Alltrim(oGet:aCols[nLinha][nPosMarca5]) == "QMT_OK" .And.	;
			Alltrim(oGet:aCols[nLinha][nPosMarca6]) == "QMT_OK" .And.	;
			Alltrim(oGet:aCols[nLinha][nPosMarca7]) == "QMT_OK" .And.	;
			Alltrim(oGet:aCols[nLinha][nPosMarca8]) == "QMT_OK" .And.	;
			Alltrim(oGet:aCols[nLinha][nPosMarca9]) == "QMT_OK" .And.	;
			Alltrim(oGet:aCols[nLinha][nPosMarcaA]) == "QMT_OK" .And.	;
			Alltrim(oGet:aCols[nLinha][nPosMarcaB]) == "QMT_OK" .And.	;
			Alltrim(oGet:aCols[nLinha][nPosMarcaC]) == "QMT_OK" .And.	;
			Alltrim(oGet:aCols[nLinha][nPosMarcaD]) == "QMT_OK"
			nRet := nRet := Rgb(161,251,142)
		ElseIf nLinha == NATGETDAD2
			nRet := rgb(255,254,145)
		Else
			nRet := rgb(255,255,255)
		Endif

	ElseIf nTipo == 3
		nRet := rgb(0,0,0)
	ElseIf nTipo == 4
		nRet := rgb(0,0,0)
	Endif	

Return(nRet)

/*----------------------------------------------------
Caio Pereira
24/10/22
Funcao do duplo click
----------------------------------------------------*/
Static Function DPRCLICK(nTipo,oGet)

	Local nLinha		:= oGet:oBrowse:nAt  
	Local nPosMarca1 	:= 0
	Local nPosMarca2 	:= 0
	Local nPosMarca3 	:= 0
	Local nPosMarca4 	:= 0
	Local nPosMarca5 	:= 0
	Local nPosMarca6 	:= 0
	Local nPosMarca7 	:= 0
	Local nPosMarca8 	:= 0
	Local nPosMarca9 	:= 0
	Local nPosMarcaA 	:= 0
	Local nPosMarcaB 	:= 0
	Local nPosMarcaC 	:= 0
	Local nPosMarcaD 	:= 0

	If nTipo == 1
		nPosMarca1 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMP"	})
		
		If Alltrim(oGet:aCols[nLinha][nPosMarca1]) <> "SIMULACAO"
			If Alltrim(oGet:aCols[nLinha][nPosMarca1]) == "QMT_OK"
				oGet:aCols[nLinha][nPosMarca1]:= "QMT_NO"
			Else
				oGet:aCols[nLinha][nPosMarca1]:= "QMT_OK"
			EndIf
		Endif

	Else

		nPosMarca1 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMP1"	})	
		nPosMarca2 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMP2"	})	
		nPosMarca3 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMP3"	})	
		nPosMarca4 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMP4"	})	
		nPosMarca5 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMP5"	})	
		nPosMarca6 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMP6"	})	
		nPosMarca7 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMP7"	})	
		nPosMarca8 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMP8"	})	
		nPosMarca9 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMP9"	})	
		nPosMarcaA 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMPA"	})	
		nPosMarcaB 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMPB"	})	
		nPosMarcaC 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMPC"	})	
		nPosMarcaD 	:= Ascan(oGet:AHEADER,{|x| x[2] == "TRB_BMPD"	})	

		If 	oGet:oBrowse:nColPos == nPosMarca1 .Or.	;
			oGet:oBrowse:nColPos == nPosMarca2 .Or.	;
			oGet:oBrowse:nColPos == nPosMarca3 .Or.	;
			oGet:oBrowse:nColPos == nPosMarca4 .Or.	;
			oGet:oBrowse:nColPos == nPosMarca5 .Or.	;
			oGet:oBrowse:nColPos == nPosMarca6 .Or.	;
			oGet:oBrowse:nColPos == nPosMarca7 .Or.	;
			oGet:oBrowse:nColPos == nPosMarca8 .Or.	;
			oGet:oBrowse:nColPos == nPosMarca9 .Or.	;
			oGet:oBrowse:nColPos == nPosMarcaA .Or.	;
			oGet:oBrowse:nColPos == nPosMarcaB .Or.	;
			oGet:oBrowse:nColPos == nPosMarcaC .Or.	;
			oGet:oBrowse:nColPos == nPosMarcaD

			If Alltrim(oGet:aCols[nLinha][oGet:oBrowse:nColPos]) == "QMT_OK"
				oGet:aCols[nLinha][oGet:oBrowse:nColPos]:= "QMT_NO"
			Else
				oGet:aCols[nLinha][oGet:oBrowse:nColPos]:= "QMT_OK"
			EndIf
		EndIf			
	EndIf		

	oGet:oBrowse:Refresh()

Return()

/*----------------------------------------------------
Caio Pereira
24/10/22
Cria grid dos itens dos pedidos
----------------------------------------------------*/
Static Function DPRCARPV()

	Local nX	:= 0

	Local aCamposConf	:= {"C5_FILIAL","C5_NUM","C5_CLIENTE","C5_LOJAENT","C5_DESCCLI","C5_DTMINFT","C5_ENTRPAR","C5_TRANSP","C5_TIPOCLI","C5_TABELA","C5_CONDPAG","C5_XDTCLIE","C5_VEND1","C5_ENDENT","C5_BAIRROE","C5_CEPE","C5_MUNE","C5_ESTE","C5_COMPLEM","C5_TPFRETE","C5_FRETE","C5_XTXVEND","C5_XAMOST","C5_MOEDA","C5_XPNOKI","C5_XPEDPAR"}
	Local xConteudo		:= Nil
	Local cTituloC		:= ""
	Local nGravaS		:= 0
	Local nGravaN		:= 0
	Local cBlqCred      := ""

	aHeader1	:= {}
	aCols1		:= {}

	aHeader2	:= {}
	aCols2		:= {}

	aAdd(aHeader1,{"Ok?"			,"TRB_BMP"			,"@BMP"								,10		,0	,""						,"","C","",""})
	Aadd(aHeader1,{"Campo"			,"TRB_CAMPO"		,""									,20		,0	,""						,"","C","",""})
	Aadd(aHeader1,{"Conteudo"		,"TRB_CONTE"		,""									,100	,0	,""						,"","C","",""})
	Aadd(aHeader1,{""				,"VAZIO"			,""									,100	,0	,""						,"","C","",""})
	
	Aadd(aCols1,Array(Len(aHeader1)+1))

	If Select("TRB3")
		TRB3->(DbCloseArea())
	Endif

	BeginSql Alias "TRB3"
		SELECT SUM(C6_VALOR) TOTALPED FROM %Table:SC6% SC6

		INNER JOIN %Table:SF4% SF4
		ON F4_FILIAL = C6_FILIAL
		AND F4_CODIGO = C6_TES
		AND SF4.%NotDel%

		WHERE C6_FILIAL = %Exp:SC5->C5_FILIAL%
		AND C6_NUM 		= %Exp:SC5->C5_NUM%
		AND F4_DUPLIC	= 'S'
		AND SC6.%NotDel%
	EndSql

	If TRB3->(Eof()) .Or. TRB3->TOTALPED == 0
		cBlqCred:= ""
	Else
		lRet := MaAvalCred(SC5->C5_CLIENTE,SC5->C5_LOJACLI,TRB3->TOTALPED,SC5->C5_MOEDA,.T.,@cBlqCred)
	Endif		

	If Empty(cBlqCred)
		aCols1[Len(aCols1)][3]	:= "00 - Crédito Liberado"
	ElseIf cBlqCred == "01" 		
		aCols1[Len(aCols1)][3]	:= "01 - Bloqueio de Crédito por Valor"
	ElseIf cBlqCred == "02" 		
		aCols1[Len(aCols1)][3]	:= "02 - Bloqueio gerado por falta de Estoque"		
	ElseIf cBlqCred == "04" 		
		aCols1[Len(aCols1)][3]	:= "04 - Vencimento do Limite de Crédito"
	ElseIf cBlqCred == "09" 		
		aCols1[Len(aCols1)][3]	:= "09 - Liberação de Crédito Rejeitada"
	ElseIf cBlqCred == "10" 		
		aCols1[Len(aCols1)][3]	:= "10 - Faturado"
	Else
		aCols1[Len(aCols1)][3]	:= "XX - Outros"
	Endif		
	aCols1[Len(aCols1)][1]	:= "SIMULACAO"
	aCols1[Len(aCols1)][2]	:= "Crédito ok?"
	aCols1[Len(aCols1)][4]	:= ""	
	aCols1[Len(aCols1)][5]	:= .F.

	For nX:= 1 To Len(aCamposConf)

		Aadd(aCols1,Array(Len(aHeader1)+1))
		aCols1[Len(aCols1)][Len(aHeader1)+1]:= .F.	

		SX3->(DbSetOrder(2))
		If SX3->(DbSeek(Padr(aCamposConf[nX],10)))
			cTituloC		:= SX3->X3_TITULO

			If SX3->X3_TIPO == "N"
				xConteudo:= Transform( &("SC5->"+aCamposConf[nX]),"@E 999,999,999.99")
			ElseIf SX3->X3_TIPO == "D"
				xConteudo:= DTOC(&("SC5->"+aCamposConf[nX]))
			Else
				xConteudo:= &("SC5->"+aCamposConf[nX])
			EndIf
		EndIf			

		If Alltrim(SX3->X3_CAMPO) == "C5_TRANSP"
			xConteudo+=" - "+Posicione("SA4",1,xFilial("SA4")+xConteudo,"A4_NREDUZ")
		ElseIf Alltrim(SX3->X3_CAMPO) == "C5_CONDPAG"
			xConteudo+=" - "+Posicione("SE4",1,xFilial("SE4")+xConteudo,"E4_DESCRI")						
		ElseIf Alltrim(SX3->X3_CAMPO) == "C5_TABELA"
			xConteudo+=" - "+Posicione("DA0",1,xFilial("DA0")+xConteudo,"DA0_DESCRI")									
		ElseIf Alltrim(SX3->X3_CAMPO) == "C5_VEND1"
			xConteudo+=" - "+Posicione("SA3",1,xFilial("SA3")+xConteudo,"A3_NREDUZ")												
		ElseIf Alltrim(SX3->X3_CAMPO) == "C5_XAMOST"
			xConteudo+=" - "+If(xConteudo=="1","Não","Sim")			
		ElseIf Alltrim(SX3->X3_CAMPO) == "C5_ENTRPAR"
			xConteudo+=" - "+If(xConteudo=="1","Sim","Não")
		ElseIf Alltrim(SX3->X3_CAMPO) == "C5_MOEDA"
			xConteudo:= If(&("SC5->"+aCamposConf[nX])==1,"1 - Real","2 - Dolar")
		ElseIf Alltrim(SX3->X3_CAMPO) == "C5_TPFRETE"
			If &("SC5->"+aCamposConf[nX])=="C"
				xConteudo:= "C - CIF"
			ElseIf &("SC5->"+aCamposConf[nX])=="F"
				xConteudo:= "F - FOB"
			Else
				xConteudo:= "S - Sem Frete"
			Endif				
		ElseIf Alltrim(SX3->X3_CAMPO) == "C5_XPNOKI"
			xConteudo+=" - "+If(xConteudo=="1","Sim","Não")			
		ElseIf Alltrim(SX3->X3_CAMPO) == "C5_TIPOCLI"
			xConteudo:= Alltrim(&("SC5->"+aCamposConf[nX]))
			If xConteudo == "F"
				xConteudo:= "F - Cons.Final"
			ElseIf xConteudo == "L"			
				xConteudo:= "L - Prod.Rural"	
			ElseIf xConteudo == "R"			
				xConteudo:= "R - Revendedor"	
			ElseIf xConteudo == "S"			
				xConteudo:= "S - Solidario"	
			ElseIf xConteudo == "X"			
				xConteudo:= "X - Exportacao/Importacao"	
			EndIf
		Endif

		aCols1[Len(aCols1)][1]	:= "QMT_NO"
		aCols1[Len(aCols1)][2]	:= cTituloC
		aCols1[Len(aCols1)][3]	:= Alltrim(xConteudo)
		aCols1[Len(aCols1)][4]	:= ""
		aCols1[Len(aCols1)][5]	:= .F.
		
	Next nX

	Aadd(aHeader2,{"Item"					,"C6_ITEM"			,""									,TAMSX3("C6_ITEM")[1]		,0	,""						,"","C","",""})
	aAdd(aHeader2,{"Ok?","TRB_BMP1","@BMP",10,0,"","","C","",""})
	Aadd(aHeader2,{"Codigo"					,"C6_PRODUTO"		,""									,TAMSX3("C6_PRODUTO")[1]	,0	,""						,"","C","",""})
	aAdd(aHeader2,{"Ok?","TRB_BMP2","@BMP",10,0,"","","C","",""})
	Aadd(aHeader2,{"Descrição"				,"C6_DESCRI"		,""									,30							,0	,""						,"","C","",""})
	aAdd(aHeader2,{"Ok?","TRB_BMP3","@BMP",10,0,"","","C","",""})
	Aadd(aHeader2,{"Qtde"					,"C6_QTDVEN"		,PesqPict("SB2","B2_QATU") 			,TAMSX3("C6_QTDVEN")[1]		,2	,""						,"","N","",""})
	aAdd(aHeader2,{"Ok?","TRB_BMP4","@BMP",10,0,"","","C","",""})
	Aadd(aHeader2,{"Preço Pedido"			,"C6_PRCVEN"		,PesqPict("SF2","F2_VALBRUT")		,TAMSX3("C6_PRCVEN")[1]		,2	,""						,"","N","",""})
	aAdd(aHeader2,{"Ok?","TRB_BMP5","@BMP",10,0,"","","C","",""})
	Aadd(aHeader2,{"Preço Tabela"			,"C6_PRUNIT"		,PesqPict("SF2","F2_VALBRUT")		,TAMSX3("C6_PRUNIT")[1]		,2	,""						,"","N","",""})
	aAdd(aHeader2,{"Ok?","TRB_BMPB","@BMP",10,0,"","","C","",""})
	Aadd(aHeader2,{"Preço Regra de Negocio"	,"TMP_REGRAN"		,PesqPict("SF2","F2_VALBRUT")		,TAMSX3("C6_PRUNIT")[1]		,2	,""						,"","N","",""})
	aAdd(aHeader2,{"Ok?","TRB_BMPA","@BMP",10,0,"","","C","",""})	
	Aadd(aHeader2,{"Validado pela Controladoria"			,"TMP_VLDCONT"						,"",50							,0	,""						,"","C","",""})
	aAdd(aHeader2,{"Ok?","TRB_BMP6","@BMP",10,0,"","","C","",""})
	Aadd(aHeader2,{"Entrega"				,"C6_ENTREG"		,""									,TAMSX3("C6_ENTREG")[1]		,0	,""						,"","D","",""})
	aAdd(aHeader2,{"Ok?","TRB_BMP7","@BMP",10,0,"","","C","",""})
	Aadd(aHeader2,{"Gravação"				,"C6_XGRLOGO"		,""									,TAMSX3("C6_XGRLOGO")[1]	,0	,""						,"","C","",""})
	aAdd(aHeader2,{"Ok?","TRB_BMP8","@BMP",10,0,"","","C","",""})
	Aadd(aHeader2,{"Historico Gravação"			,"TMP_HISTG"		,""									,TAMSX3("B1_XEXISST")[1]		,0	,""						,"","C","",""})
	aAdd(aHeader2,{"Ok?","TRB_BMPD","@BMP",10,0,"","","C","",""})			
	Aadd(aHeader2,{"Pedido Cliente"			,"C6_PEDCLI"		,""									,TAMSX3("C6_PEDCLI")[1]		,0	,""						,"","C","",""})
	aAdd(aHeader2,{"Ok?","TRB_BMP9","@BMP",10,0,"","","C","",""})
	Aadd(aHeader2,{"Necessita Software"			,"B1_XEXISST"		,""									,TAMSX3("B1_XEXISST")[1]		,0	,""						,"","C","",""})
	aAdd(aHeader2,{"Ok?","TRB_BMPC","@BMP",10,0,"","","C","",""})	

	SX3->(DbSetOrder(1))
	If SX3->(DbSeek("SC6"))
		While SX3->(!Eof()) .And. SX3->X3_ARQUIVO == "SC6"
			If X3USO(SX3->X3_USADO) .And. cNivel >= SX3->X3_NIVEL .And. SX3->X3_CONTEXT <> "V" .And. !Alltrim(SX3->X3_CAMPO) $ "C6_FILIAL|C6_NUM|C6_MOPC|C6_VDOBS|C6_ITEM|C6_PRODUTO|C6_DESCRI|C6_QTDVEN|C6_PRCVEN|C6_PRUNIT|C6_ENTREG|C6_XGRLOGO|C6_PEDCLI"
         		AAdd(aHeader2,	{AllTrim(X3Titulo())	,;
								SX3->X3_CAMPO			,;
								SX3->X3_PICTURE			,;
								SX3->X3_TAMANHO			,;
 								SX3->X3_DECIMAL			,;
								SX3->X3_VALID			,;
								SX3->X3_USADO			,;
								SX3->X3_TIPO			,;
								SX3->X3_F3				,;
								SX3->X3_CONTEXT			})
    		EndIf
			SX3->(dbSkip())
		EndDo	
	EndIf

	If Select("TRB3") > 0
		TRB3->(DbCloseArea())
	EndIf

	BeginSql Alias "TRB3"
		SELECT * FROM %Table:SC6% SC6

		INNER JOIN %Table:SB1% SB1
		ON B1_FILIAL = %xFilial:SB1%
		AND B1_COD = C6_PRODUTO
		AND SB1.%NotDel%

		WHERE C6_FILIAL 	= %Exp:SC5->C5_FILIAL%
		AND C6_NUM			= %Exp:SC5->C5_NUM%
		AND SC6.%NotDel%
	EndSql
	
	While TRB3->(!Eof())
		
		lBitmap:= .F.
		Aadd(aCols2,Array(Len(aHeader2)+1))
		aCols2[Len(aCols2)][Len(aHeader2)+1]:= .F.
		For nX:= 1 To Len(aHeader2)		

			If lBitmap .And. nX <= 26
				aCols2[Len(aCols2)][nX]:= "QMT_NO"
				lBitmap:= .F.
				Loop
			EndIf			

			lBitmap:= .T.

			If aHeader2[nX][8] == "D"
				aCols2[Len(aCols2)][nX]:= STOD(&("TRB3->"+aHeader2[nX][2]))
			Else

				If Alltrim(aHeader2[nX][2]) == "C6_PRUNIT"
					aCols2[Len(aCols2)][nX]:= Round(DPRRETPRC(TRB3->C6_PRODUTO,Alltrim(Str(TRB3->C6_QTDVEN))),2)
				ElseIf Alltrim(aHeader2[nX][2]) == "TMP_VLDCONT"
					aCols2[Len(aCols2)][nX]:= DPRLOGCT()
				ElseIf Alltrim(aHeader2[nX][2]) == "TMP_REGRAN"
					aCols2[Len(aCols2)][nX]:= Round(DPRREGNG(),2)
				ElseIf Alltrim(aHeader2[nX][2]) == "TMP_HISTG"

					nGravaS:= 0
					nGravaN:= 0

					If Select("TRB1") > 0
						TRB1->(DbCloseArea())
					EndIf

					BeginSql Alias "TRB1"
						SELECT TOP 10 SC6.R_E_C_N_O_ C6_RECNO,* FROM %Table:SC6% SC6
						WHERE C6_FILIAL 	BETWEEN '' AND 'ZZ'
						AND C6_CLI		= %Exp:SC5->C5_CLIENTE%
						AND C6_LOJA		= %Exp:SC5->C5_LOJACLI%
						AND C6_PRODUTO	= %Exp:TRB3->C6_PRODUTO%
						AND C6_BLQ		<> 'R' 
						AND C6_NUM 		<> %Exp:SC5->C5_NUM% 
						AND SC6.%NotDel%
						ORDER BY SC6.R_E_C_N_O_ DESC
					EndSql

					While TRB1->(!Eof())
						
						If TRB1->C6_XGRLOGO == "1"
							nGravaS+=1
						Else					
							nGravaN+=1
						Endif					

						TRB1->(DbSkip())
					EndDo

					If nGravaS >= nGravaN .And. nGravaS <> 0
						xConteudo	:= "Grava - Sim"	
					Else
						xConteudo	:= "Grava - Não"	
					Endif

					aCols2[Len(aCols2)][nX]:= xConteudo

				Else				
					aCols2[Len(aCols2)][nX]:= &("TRB3->"+aHeader2[nX][2])
				Endif

			EndIf					
		Next nX
		TRB3->(DbSkip())
	EndDo

Return()

/*----------------------------------------------------
Caio Pereira
24/10/22
Carrega preco de tabela
----------------------------------------------------*/
 Static Function DPRRETPRC(cProd,cQtde)

    Local cMvEstado   := GetMv("MV_ESTADO")
    Local cMvNorte    := GetMv("MV_NORTE")
    Local cTpOper     := ""    

   SA1->(DbSetOrder(1))    
    If SA1->(DbSeek(xFilial("SA1") + SC5->C5_CLIENTE + SC5->C5_LOJACLI))
        cCli    := SA1->A1_COD
        cLoja   := SA1->A1_LOJA

        Do Case
            Case SA1->A1_EST == cMvEstado
                cTpOper := "1"
            Case SA1->A1_EST != cMvEstado
                If (SA1->A1_EST $ cMvNorte) .And. !(cMvEstado $ cMvNorte)
                    cTpOper := "3"
                Else
                    cTpOper := "2"
                EndIf						
        EndCase		

        If SA1->A1_EST == "EX"
            cTpOper := "1"
        Endif

    EndIf    

	If Select("TRB2") > 0
		TRB2->(DbCloseArea())
	EndIf

	BeginSql Alias "TRB2"
		SELECT * FROM %Table:DA1% DA1
		WHERE DA1_FILIAL    = %Exp:xFilial("DA0")%
		AND DA1_CODTAB      = %Exp:SC5->C5_TABELA% 
		AND DA1_CODPRO      = %Exp:cProd% 
		AND DA1_MOEDA       = %Exp:Alltrim(Str(SC5->C5_MOEDA))% 
		AND ( DA1_TPOPER    = %Exp:cTpOper% OR DA1_TPOPER = '4' )
		AND DA1_QTDLOT      >= %Exp:cQtde% 
		AND DA1.%NotDel%
		ORDER BY DA1_PRCVEN DESC
	EndSql

Return(TRB2->DA1_PRCVEN)

/*----------------------------------------------------
Caio Pereira
24/10/22
Carrega regra de negocio
----------------------------------------------------*/
Static Function DPRREGNG()

	SA1->(DbSetOrder(1))
	SA1->(DbSeek( xFilial("SA1") + SC5->C5_CLIENTE + SC5->C5_LOJACLI))

Return(U_DPRFAT9B(SA1->A1_CGC,SC5->C5_CONDPAG,TRB3->C6_PRODUTO,TRB3->C6_QTDVEN,SC5->C5_TABELA,.F.,SC5->C5_MOEDA,If(SA1->A1_EST=="EX",2,1))[1])

/*----------------------------------------------------
Caio Pereira
24/10/22
Busca se item esta aprovado pela controladoria
----------------------------------------------------*/
Static Function DPRLOGCT()

	Local cRet	:= ""

	Local nPosPrc 	:= Ascan(aHeader2,{|x| x[2] == "C6_PRCVEN"	})	
	Local nPosTab 	:= Ascan(aHeader2,{|x| x[2] == "C6_PRUNIT"	})	
	Local nPosReg 	:= Ascan(aHeader2,{|x| x[2] == "TMP_REGRAN"	})	

	If Select("TRB2") > 0
		TRB2->(DbCloseArea())
	EndIf

	BeginSql Alias "TRB2"
		SELECT TOP 1 ADZ_REVISA,ADZ_XCONTR,ADZ_LOGCT FROM %Table:SCK% SCK

		INNER JOIN %Table:ADZ% ADZ
		ON ADZ_FILIAL	= CK_FILIAL
		AND ADZ_PROPOS	= CK_PROPOST
		AND ADZ_ITEM	= CK_ITEMPRO
		AND ADZ.%NotDel%

		WHERE CK_FILIAL = %Exp:TRB3->C6_FILIAL%
		AND CK_NUMPV	= %Exp:TRB3->C6_NUM%
		AND CK_PRODUTO	= %Exp:TRB3->C6_PRODUTO%
		AND SCK.%NotDel%
		ORDER BY  ADZ_REVISA DESC
	EndSql

	If TRB2->(!Eof()) .And. !Empty(TRB2->ADZ_XCONTR)
		If !Empty(TRB2->ADZ_LOGCT)
			If Empty(Separa(TRB2->ADZ_LOGCT,"|")[1])
				cRet	:= "Sem Validação"
			Else
				cRet	:= Alltrim(Iif(TRB2->ADZ_XCONTR=="1","Sim","Nao"))+" - "+Alltrim(TRB2->ADZ_LOGCT)
			EndIf
		EndIf		
	Else
		If aCols2[Len(aCols2)][nPosPrc] <> aCols2[Len(aCols2)][nPosTab] .Or. aCols2[Len(aCols2)][nPosPrc] <> aCols2[Len(aCols2)][nPosReg]
			cRet	:= "Preço divergente, verifique com a controladoria."
		Else
			cRet	:= "Preço ok."
		Endif	
	EndIf		

Return(cRet)

/*----------------------------------------------------
Caio Pereira
24/10/22
Libera pedido de venda
----------------------------------------------------*/
Static FUnction DPRLIBPED()

	Local nQtdLib  := 0
	Local nQtdLib2 := 0
	Local lLiberOk := .T.
	Local lCredito := .T.
	Local lEstoque := .F.
	Local lItLib   := .F.
	Local lAvalCred:= .T.
	
	If !Empty(SC5->C5_NROPOR) .And. Getmv("DP_FAT87A1",,.T.)	
		AD1->(DbSetOrder(1))
		If AD1->(DbSeek( xFilial("AD1") + SC5->C5_NROPOR + "01"))
			If AD1->AD1_XAPRV == "1"
				lAvalCred:= .F.
			Endif
		Endif
	EndIf

	If Select("TRB1") > 0
		TRB1->(DbCloseArea())
	EndIf

	BeginSql Alias "TRB1"
		SELECT SC6.R_E_C_N_O_ C6_RECNO,* FROM %Table:SC6% SC6
		WHERE C6_FILIAL = %xFilial:SC6%
		AND C6_NUM 		= %Exp:SC5->C5_NUM%
		AND SC6.%NotDel%
	EndSql

	While TRB1->(!Eof())
		
		SC6->(DbGoTo(TRB1->C6_RECNO))

		nQtdLib := ( TRB1->C6_QTDVEN - ( TRB1->C6_QTDEMP + TRB1->C6_QTDENT ) )

		If nQtdLib <> 0 .Or. (MaTesSel(SC6->C6_TES) .And. MaTesLZero()) .Or. Ma440Compl()
			lItLib := .T.
			If ( SC5->C5_TIPLIB<>"2" )
				nQtdLib := nQtdLib
				nQtdLib2:= If( Empty( TRB1->C6_QTDLIB2 ), NIL, TRB1->C6_QTDLIB2 )
				nQtdLib := MaLibDoFat(SC6->(RecNo()),nQtdLib,@lCredito,@lEstoque,lAvalCred,.T.,.T.,.F.,NIL,NIL,NIL,NIL,NIL,NIL,nQtdLib2)
			EndIf
		EndIf

		If ( SC6->C6_QTDVEN > SC6->C6_QTDEMP + SC6->C6_QTDENT .And. lLiberOk .And. AllTrim(SC6->C6_BLQ)<>"R")
			lLiberOk := .F.
		EndIf

		TRB1->(DbSkip())
	EndDo
	
	If ( SC5->C5_TIPLIB=="2" .And. lItLib )
		MaAvLibPed(SC5->C5_NUM,lLiber,lTransf,@lLiberOk)
	EndIf
	
	If ( lLiberOk )
		dbSelectArea("SC5")
		RecLock("SC5")
			SC5->C5_LIBEROK := "S"
		MsUnlock()
	EndIf

	If !lAvalCred
				
		If Select("TRB1") > 0
			TRB1->(DbCloseArea())
		EndIf

		BeginSql Alias "TRB1"
			SELECT SC9.R_E_C_N_O_ C9_RECNO,* FROM %Table:SC9% SC9

			INNER JOIN %Table:SC6% SC6
			ON C6_FILIAL 	= C9_FILIAL
			AND C6_NUM 		= C9_PEDIDO
			AND C6_PRODUTO	= C9_PRODUTO
			AND C6_ITEM		= C9_ITEM
			AND SC6.%NotDel%

			INNER JOIN %Table:SF4% SF4
			ON F4_FILIAL 	= %xFilial:SF4%
			AND F4_CODIGO 	= C6_TES
			AND SF4.%NotDel%					

			WHERE C9_FILIAL = %xFilial:SC9%
			AND C9_PEDIDO 	= %Exp:SC5->C5_NUM%
			AND C9_BLCRED	<> '10'
			AND SC6.%NotDel%
		EndSql			

		SA1->(DbSetOrder(1))
		SA1->(DbSeek(xFilial("SA1") + SC5->C5_CLIENTE + SC5->C5_LOJACLI))

		While TRB1->(!Eof())
			
			If TRB1->F4_DUPLIC=="S" .And. !SC5->C5_TIPO$"DB" .And. !AllTrim(TRB1->C6_BLQ)$"RS"
				nMCusto  	:=  If(SA1->A1_MOEDALC > 0,SA1->A1_MOEDALC, Val(SuperGetMv("MV_MCUSTO")))
				nValAv		:=	TRB1->C9_QTDLIB*TRB1->C9_PRCVEN

				nSldLib  := xMoeda(nValAV,SC5->C5_MOEDA,nMCusto,STOD(TRB1->C9_DATALIB))
				If !Empty(TRB1->C9_BLCRED)
					RecLock('SA1',.F.)
					SA1->A1_SALPEDB -= nSldLib
					MsUnlock()
				ElseIf Empty(TRB1->C9_BLEST) .And. Empty(TRB1->C9_BLCRED)
					RecLock('SA1',.F.)
					SA1->A1_SALPEDL += nSldLib
					MsUnlock()
				EndIf

			EndIf

			SC9->(DbGoTo(TRB1->C9_RECNO))
			RecLock("SC9",.F.)
				SC9->C9_BLCRED	:= ""
			SC9->(MsUnLock())					

			TRB1->(DbSkip())
		EndDo	
										
	Endif

Return()

/*----------------------------------------------------
Caio Pereira
24/10/22
Workflow de liberação
----------------------------------------------------*/
User Function DPRENV87(cObsMail,cStatus)

	Local cHtml			:= ""

	Local cAnexo		:= ""
	Local cTo			:= GetMv("DP_FAT871",,"")
	Local cTitulo		:= "Notificação - DPR Telecomunicações - Pedido: "+SC5->C5_NUM+" - "+cStatus+" (análise crítica/crédito)"
	Local aMails		:= Separa(cTo,";")
	Local nX			:= 0

	Default cObsMail	:= ""

	cTo:=""
	For nX:= 1 To Len(aMails)
		cTo+= Alltrim(UsrRetMail(aMails[nX]))+";"
	Next nX	

	cTo			:= cTo+";"+VENDMAIL(SC5->C5_NUM)	

	cHtml	+='<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN">
	cHtml	+=' <html>
	cHtml	+=' <head>
	cHtml	+=' <meta content="text/html; charset=ISO-8859-1"
	cHtml	+=' http-equiv="content-type">
	cHtml	+=' <title>Modelo</title>
	cHtml	+=' </head>
	cHtml	+=' <body>
	cHtml	+=' <table style="text-align: left; width: 100%; font-family: Arial;"
	cHtml	+=' border="0" cellpadding="0" cellspacing="0">
	cHtml	+=' <tbody>
	cHtml	+=' <tr>
	cHtml	+=' <td style="width: 876px; text-align: center;"><span
	cHtml	+=' style="color: rgb(34, 34, 34); font-size: 18.432px; font-style: normal; font-weight: 700; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; background-color: rgb(255, 255, 255); display: inline ! important; float: none;">Informativo
	cHtml	+=' Comercial - Exclusivo<span>&nbsp;</span></span><span
	cHtml	+=' style="font-size: 18.432px; font-style: normal; font-weight: 700; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; color: rgb(51, 51, 255);">DPR
	cHtml	+=' TELECOMUNICA&Ccedil;&Otilde;ES</span></td>
	cHtml	+=' </tr>
	cHtml	+=' </tbody>
	cHtml	+=' </table>
	cHtml	+=' <br>
	cHtml	+=' <hr style="width: 100%; height: 2px;"><br>
	cHtml	+=' <table
	cHtml	+=' style="width: 100%; text-align: left; margin-left: auto; margin-right: 0px; font-family: Tahoma;"
	cHtml	+=' border="0" cellpadding="0" cellspacing="0">
	cHtml	+=' <tbody>
	cHtml	+=' <tr>
	cHtml	+=' <td style="width: 100%;">
	cHtml	+=' <div style="text-align: left;"> </div>
	cHtml	+=' <div style="text-align: center;">
	cHtml	+=' <div style="text-align: left;"><big><big><big>Informamos
	cHtml	+=' que seu pedido foi '+cStatus+'.</span></big></big></big><br>
	cHtml	+=' <big><big><big>Observa&ccedil;&atilde;o:
	cHtml	+=' Referente ao cliente '+Capital(Alltrim(Posicione("SA1",1,xFilial("SA1")+SC5->C5_CLIENTE+SC5->C5_LOJACLI,"A1_NREDUZ")))+' - '+If(Empty(cObsMail),"Sem Observação comercial",cObsMail)+'</big></big></big></div>
	cHtml	+=' <div style="font-weight: bold; text-align: left;"><small><span
	cHtml	+=' style="text-decoration: underline;"></span></small></div>
	cHtml	+=' </div>
	cHtml	+=' <div style="text-align: center;"> </div>
	cHtml	+=' </td>
	cHtml	+=' </tr>
	cHtml	+=' </tbody>
	cHtml	+=' </table>
	cHtml	+=' <br>
	cHtml	+=' <big><br>
	cHtml	+=' </big>
	cHtml	+=' <div style="text-align: center;"><br>
	cHtml	+=' <span
	cHtml	+=' style="font-style: normal; font-weight: 400; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; color: rgb(0, 0, 0); font-size: 10.8333px; line-height: normal; float: none; background-color: rgb(255, 255, 255); font-family: Arial; display: inline ! important;"><br>
	cHtml	+=' E-mail
	cHtml	+=' enviado automaticamente pelo ERP TOTVS Microsiga Protheus - DPR</span><br
	cHtml	+=' style="font-style: normal; font-weight: 400; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; color: rgb(0, 0, 0); font-size: 10.8333px; line-height: normal; background-color: rgb(255, 255, 255); font-family: Arial;">
	cHtml	+=' <font
	cHtml	+=' style="font-style: normal; font-weight: 400; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; color: rgb(0, 0, 0); line-height: normal; background-color: rgb(255, 255, 255); font-family: Arial;"
	cHtml	+=' face="Tahoma" size="2"><small><small>Importante:Essa&eacute;
	cHtml	+=' umamensagem autom&aacute;tica. Por favor,n&atilde;o responda.</small></small></font><br>
	cHtml	+=' </div>
	cHtml	+=' </body>
	cHtml	+=' </html>

	U_DPRXMAIL(cHtml,cAnexo,cTitulo+" - Data/Hora - "+DTOC(DATE())+" / "+Left(Time(),5),cTo)

Return()

/*----------------------------------------------------
Caio Pereira
24/10/22
Filtra emails corresposndetes ao processo.
----------------------------------------------------*/
Static Function VENDMAIL(cNumPed)

	Local cVend1	:= ""
	Local cVend2	:= ""
	Local cVend3	:= ""
	Local cVend4	:= ""

	Default cNumPed	:= ""

	SC5->(DbSetOrder(1))
	SC5->(DbSeek(xFilial("SC5") + cNumPed))

	cVend1	:= Alltrim(Posicione("SA3",1,xFilial("SA3") + SC5->C5_VEND1,"A3_EMAIL"))+";"
	cVend2	:= Alltrim(Posicione("SA3",1,xFilial("SA3") + SC5->C5_VEND2,"A3_EMAIL"))+";"
	cVend3	:= Alltrim(Posicione("SA3",1,xFilial("SA3") + SC5->C5_VEND3,"A3_EMAIL"))+";"
	cVend4	:= UsrRetMail(Right(Alltrim(SC5->C5_USRINC),6))+";"


Return(cVend1+cVend2+cVend3+cVend4)

/*----------------------------------------------------
Caio Pereira
24/10/22
Envia email avisando sobre analise critica pendente
----------------------------------------------------*/
User Function DPR087AN()

	Local cHtml			:= ""

	Local cAnexo		:= ""
	Local cTo			:= GetMv("DP_FAT871",,"juliana.ferreira@dpr.com.br;juliana.barros@dpr.com.br;cristiane.ferreira@dpr.com.br;isabela.rodrigues@dpr.com.br;sheila.santos@dpr.com.br;gustavo.costa@dpr.com.br")
	Local cTitulo		:= "Notificação - DPR Telecomunicações - Pedido: "+SC5->C5_NUM+" - (análise crítica pendente) - Cliente "+Alltrim(Posicione("SA1",1,xFilial("SA1") + SC5->C5_CLIENTE + SC5->C5_LOJACLI,"A1_NREDUZ"))

	Local aMails		:= Separa(cTo,";")
	Local nX			:= 0
	Local cTpVen		:= Alltrim(Posicione("SA3",1,xFilial("SA3") + SC5->C5_VEND1,"A3_TIPO"))

	cTo:=""
	For nX:= 1 To Len(aMails)

		If cTpVen $ " |I" .And. Alltrim(aMails[nX]) $ GetMv("DP_VDET87A",,"001177")
			Loop
		ElseIf cTpVen $ "E" .And. Alltrim(aMails[nX]) $ GetMv("DP_VDET87B",,"001067")
			Loop
		EndIf
			
		cTo+= Alltrim(UsrRetMail(aMails[nX]))+";"
	Next nX	

	cTo+=";"+VENDMAIL(SC5->C5_NUM)	 

	If !Empty(SC5->C5_XUSRCRT) .Or. !Empty(SC5->C5_XREPANL)
		FWAlertError("Pedido não pode ser manipulado, verifique.", "DPR Telecomunicações")        
		Return()
	EndIf	

	If SC5->C5_XPNOKI == "1"
		If Empty(SC5->C5_XPEDPAR) .And. DPRFILPROD()
			FWAlertError("Esse pedido está sem o vinculo do pedido de licença/hardware, por favor verifique o campo 'pedido par' na aba principal.", "DPR Telecomunicações")        
			Return()		
		EndIf			
	EndIf

	RecLock("SC5",.F.)		
		SC5->C5_XLOGEA	:= __cUserID+" | "+cUserName+" | "+"Data - "+DTOC(DDATABASE)+" | Hora: "+Left(Time(),5)            
	SC5->(MsUnLock())

	cTexto:= U_DPR87Z20("Enviado - Análise Crítica")

	cHtml	+='<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN">
	cHtml	+=' <html>
	cHtml	+=' <head>
	cHtml	+=' <meta content="text/html; charset=ISO-8859-1"
	cHtml	+=' http-equiv="content-type">
	cHtml	+=' <title>Modelo</title>
	cHtml	+=' </head>
	cHtml	+=' <body>
	cHtml	+=' <table style="text-align: left; width: 100%; font-family: Arial;"
	cHtml	+=' border="0" cellpadding="0" cellspacing="0">
	cHtml	+=' <tbody>
	cHtml	+=' <tr>
	cHtml	+=' <td style="width: 876px; text-align: center;"><span
	cHtml	+=' style="color: rgb(34, 34, 34); font-size: 18.432px; font-style: normal; font-weight: 700; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; background-color: rgb(255, 255, 255); display: inline ! important; float: none;">Informativo
	cHtml	+=' Comercial - Exclusivo<span>&nbsp;</span></span><span
	cHtml	+=' style="font-size: 18.432px; font-style: normal; font-weight: 700; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; color: rgb(51, 51, 255);">DPR
	cHtml	+=' TELECOMUNICA&Ccedil;&Otilde;ES</span></td>
	cHtml	+=' </tr>
	cHtml	+=' </tbody>
	cHtml	+=' </table>
	cHtml	+=' <br>
	cHtml	+=' <hr style="width: 100%; height: 2px;"><br>
	cHtml	+=' <table
	cHtml	+=' style="width: 100%; text-align: left; margin-left: auto; margin-right: 0px; font-family: Tahoma;"
	cHtml	+=' border="0" cellpadding="0" cellspacing="0">
	cHtml	+=' <tbody>
	cHtml	+=' <tr>
	cHtml	+=' <td style="width: 100%;">
	cHtml	+=' <div style="text-align: left;"> </div>
	cHtml	+=' <div style="text-align: center;">
	cHtml	+=' <div style="text-align: left;"><big><big><big>Informamos
	cHtml	+=' que o pedido '+SC5->C5_NUM+' encontra-se disponível para análise crítica.<br><br>'+If(Empty(cTexto),'Sem observação','Observação: '+cTexto)+'</span></big></big></big></div>
	cHtml	+=' <div style="font-weight: bold; text-align: left;"><small><span
	cHtml	+=' style="text-decoration: underline;"></span></small></div>
	cHtml	+=' </div>
	cHtml	+=' <div style="text-align: center;"> </div>
	cHtml	+=' </td>
	cHtml	+=' </tr>
	cHtml	+=' </tbody>
	cHtml	+=' </table>
	cHtml	+=' <br>
	cHtml	+=' <big><br>
	cHtml	+=' </big>
	cHtml	+=' <div style="text-align: center;"><br>
	cHtml	+=' <span
	cHtml	+=' style="font-style: normal; font-weight: 400; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; color: rgb(0, 0, 0); font-size: 10.8333px; line-height: normal; float: none; background-color: rgb(255, 255, 255); font-family: Arial; display: inline ! important;"><br>
	cHtml	+=' E-mail
	cHtml	+=' enviado automaticamente pelo ERP TOTVS Microsiga Protheus - DPR</span><br
	cHtml	+=' style="font-style: normal; font-weight: 400; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; color: rgb(0, 0, 0); font-size: 10.8333px; line-height: normal; background-color: rgb(255, 255, 255); font-family: Arial;">
	cHtml	+=' <font
	cHtml	+=' style="font-style: normal; font-weight: 400; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; color: rgb(0, 0, 0); line-height: normal; background-color: rgb(255, 255, 255); font-family: Arial;"
	cHtml	+=' face="Tahoma" size="2"><small><small>Importante:Essa&eacute;
	cHtml	+=' umamensagem autom&aacute;tica. Por favor,n&atilde;o responda.</small></small></font><br>
	cHtml	+=' </div>
	cHtml	+=' </body>
	cHtml	+=' </html>

	U_DPRXMAIL(cHtml,cAnexo,cTitulo+" - Data/Hora - "+DTOC(DATE())+" / "+Left(Time(),5),cTo)

	FWAlertSuccess("E-mail de análise enviado com sucesso.", "DPR Telecomunicações")

Return()

/*----------------------------------------------------
Caio Pereira
24/10/22
Verifica se o produto exige ter licença amarrado
----------------------------------------------------*/
Static Function DPRFILPROD()

	If Select("TRB1") > 0
		TRB1->(DbCloseArea())
	Endif

	BeginSql Alias "TRB1"
		SELECT * FROM %Table:SC6% SC6
		
		INNER JOIN %Table:SB1% SB1
		ON B1_FILIAL = %xFilial:SB1%
		AND B1_COD = C6_PRODUTO
		AND SB1.%NotDel%

		WHERE C6_FILIAL = %xFilial:SC6%
		AND C6_NUM 		= %Exp:SC5->C5_NUM%
		AND B1_XEXISST	= '1'
		AND SC6.%NotDel%
	EndSql

Return(TRB1->(!Eof()))

/*----------------------------------------------------
Caio Pereira
24/10/22
Envia email para diretoria
----------------------------------------------------*/
User Function DPR87MPRT(cObsMail,cStatus,lAltera)

	Local cHtml			:= ""

	Local cAnexo		:= ""
	Local cTo			:= GetMv("DP_MLPRS02",,"lvicente@dpr.com.br")
	Local cTitulo		:= ""
	Local nTotal		:= 0
	Local cLogStatus	:= ""

	Default cStatus		:= ""
	Default cObsMail	:= ""
	Default lAltera		:= .F.

	If lAltera
		cTitulo		:= "Notificação - DPR Telecomunicações - Alteração Pedido: "+SC5->C5_NUM
	Else
		cTitulo		:= "Notificação - DPR Telecomunicações - Pedido: "+SC5->C5_NUM+" - "+cStatus+" (Análise Crítica)"
	Endif		

	AD1->(DbSetOrder(1))
	AD1->(DbSeek( xFilial("AD1") + SC5->C5_NROPOR + "01"))

	SM2->(DbSetOrder(1))
	SM2->(DbSeek( DTOS(SC5->C5_EMISSAO)))

	If !Empty(cStatus)
		cLogStatus	:= Iif(Left(Alltrim(cStatus),8)=="Aprovado",Alltrim(SC5->C5_XUSRCRT),Alltrim(SC5->C5_XREPANL))
	Endif		

	cHtml+='	<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN">
	cHtml+='	<html>
	cHtml+='	<head>
	cHtml+='	<meta content="text/html; charset=ISO-8859-1"
	cHtml+='	http-equiv="content-type">
	cHtml+='	<title>Modelo</title>
	cHtml+='	</head>
	cHtml+='	<body>
	cHtml+='	<br>
	cHtml+='	<table
	cHtml+='	style="font-family: Tahoma; width: 100%; height: 168px; text-align: left; margin-left: auto; margin-right: 0px;"
	cHtml+='	border="0" cellpadding="0" cellspacing="0">
	cHtml+='	<tbody>
	cHtml+='	<tr>
	cHtml+='	<td style="width: 100%;">
	cHtml+='	<div style="text-align: left;">
	cHtml+='	<div style="text-align: center;">
	cHtml+='	<div style="text-align: left;"> <big><big><big><big><big><big><span
	cHtml+='	style="color: rgb(34, 34, 34); font-size: 18.432px; font-style: normal; font-weight: 700; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; background-color: rgb(255, 255, 255); display: inline ! important; float: none;"><span
	cHtml+='	style="text-decoration: underline;"></span></span></big></big></big></big></big></big>
	cHtml+='	<table style="text-align: left; width: 158px; height: 72px;"
	cHtml+='	border="0" cellpadding="0" cellspacing="0">
	cHtml+='	<tbody>
	cHtml+='	<tr>
	cHtml+='	<td><img style="width: 158px; height: 65px;"
	cHtml+='	alt=""
	cHtml+='	src="https://www.dpr.com.br/media/logo/websites/1/Logo.png"></td>
	cHtml+='	</tr>
	cHtml+='	</tbody>
	cHtml+='	</table>
	cHtml+='	<big><big><big><big><big><big><span
	cHtml+='	style="color: rgb(34, 34, 34); font-size: 18.432px; font-style: normal; font-weight: 700; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; background-color: rgb(255, 255, 255); display: inline ! important; float: none;"><span
	cHtml+='	style="text-decoration: underline;"></span><br>
	cHtml+='	</span></big></big></big></big><span
	cHtml+='	style="font-weight: bold;">WORKFLOW - PEDIDO DE VENDA - </span><span
	cHtml+='	style="color: rgb(51, 51, 255); font-weight: bold;">DPR
	cHtml+='	TELECOMUNICA&Ccedil;&Otilde;ES</span></big></big></div>
	cHtml+='	<hr style="width: 100%; height: 2px;"><big><big><big><big><big><big><span
	cHtml+='	style="font-size: 18.432px; font-style: normal; font-weight: 700; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; color: rgb(51, 51, 255);"></span></big></big></big></big></big></big></div>
	cHtml+='	<div style="text-align: center;"><small> </small>
	cHtml+='	<div style="text-align: left;"><span
	cHtml+='	style="font-weight: bold; font-family: Calibri;">Pedido:
	cHtml+='	'+Alltrim(SC5->C5_NUM)+' - Oportunidade: '+Alltrim(AD1->AD1_XNUMCR)+' - Proposta: '+Alltrim(AD1->AD1_XPROP)+'<br>
	cHtml+='	Status: <span style="color: rgb(255, 0, 0);">'+cStatus+'<br>
	cHtml+='	</span></span><span
	cHtml+='	style="font-weight: bold; font-family: Calibri;">Log da
	cHtml+='	aprova&ccedil;&atilde;o/reprova&ccedil;&atilde;o:&nbsp;</span><span
	cHtml+='	style="font-weight: bold; font-family: Calibri;"><span
	cHtml+='	style="color: rgb(51, 102, 255);">'+cLogStatus+'<br>
	cHtml+='	</span></span><small></small><span
	cHtml+='	style="font-weight: bold; font-family: Calibri;">Observação: </span><span
	cHtml+='	style="font-weight: bold; font-family: Calibri;"><span
	cHtml+='	style="color: rgb(51, 102, 255);">'+Alltrim(cObsMail)+'</span></span></div>
	cHtml+='	</div>
	cHtml+='	<small><span style="font-weight: bold;"><big><span
	cHtml+='	style="font-family: Calibri;">Emiss&atilde;o:&nbsp;</span><span
	cHtml+='	style="color: rgb(51, 102, 255); font-family: Calibri;"></span></big></span></small><span
	cHtml+='	style="font-weight: bold; font-family: Calibri;"><span
	cHtml+='	style="color: rgb(51, 102, 255);">'+DTOC(SC5->C5_EMISSAO)+'</span></span><br
	cHtml+='	style="font-family: Calibri;">
	cHtml+='	<small><span style="font-weight: bold;"><big><span
	cHtml+='	style="color: rgb(51, 102, 255); font-family: Calibri;"></span>
	cHtml+='	<span style="font-family: Calibri;">Cliente:&nbsp;</span><span
	cHtml+='	style="color: rgb(51, 102, 255); font-family: Calibri;"></span></big></span></small><span
	cHtml+='	style="font-weight: bold; font-family: Calibri;"><span
	cHtml+='	style="color: rgb(51, 102, 255);">'+SC5->C5_CLIENTE+'-'+SC5->C5_LOJACLI+'-'+Alltrim(Capital(Alltrim(Posicione("SA1",1,xFilial("SA1")+SC5->C5_CLIENTE+SC5->C5_LOJACLI,"A1_NREDUZ"))))+'</span></span><br
	cHtml+='	style="font-family: Calibri;">
	cHtml+='	<small><span style="font-weight: bold;"><big><span
	cHtml+='	style="color: rgb(51, 102, 255); font-family: Calibri;"></span>
	cHtml+='	<span style="font-family: Calibri;">Vendedor: </span><span
	cHtml+='	style="color: rgb(51, 102, 255); font-family: Calibri;"></span></big></span></small><span
	cHtml+='	style="font-weight: bold; font-family: Calibri;"><span
	cHtml+='	style="color: rgb(51, 102, 255);">'+SC5->C5_VEND1+'-'+Posicione("SA3",1,xFilial("SA3")+SC5->C5_VEND1,"A3_NREDUZ")+'</span></span><small><span
	cHtml+='	style="font-weight: bold;"><big><span
	cHtml+='	style="color: rgb(51, 102, 255); font-family: Calibri;"></span><br
	cHtml+='	style="font-family: Calibri;">
	cHtml+='	<span style="font-family: Calibri;">Condi&ccedil;&atilde;o
	cHtml+='	de Pagto:&nbsp;</span></big><span
	cHtml+='	style="color: rgb(51, 102, 255);"><big><span
	cHtml+='	style="font-family: Calibri;"></span></big></span></span></small><span
	cHtml+='	style="font-weight: bold; font-family: Calibri;"><span
	cHtml+='	style="color: rgb(51, 102, 255);">'+SC5->C5_CONDPAG+'-'+Posicione("SE4",1,xFilial("SE4")+SC5->C5_CONDPAG,"E4_DESCRI")+'</span></span><br>
	cHtml+='	<small><span style="font-weight: bold;"><span
	cHtml+='	style="color: rgb(51, 102, 255);"><big><span
	cHtml+='	style="font-family: Calibri;"></span></big></span></span><span
	cHtml+='	style="font-weight: bold;"><big><span
	cHtml+='	style="font-family: Calibri;">Moeda: </span></big></span></small><span
	cHtml+='	style="font-weight: bold; font-family: Calibri;"><span
	cHtml+='	style="color: rgb(51, 102, 255);">'+Iif(SC5->C5_MOEDA==1,"Real","Dólar - Cotação:"+Alltrim(Transform(SM2->M2_MOEDA2,"@E 999,999,999.99")))+'</span></span><small><br>

	If Select("TRB1") > 0
		TRB1->(DbCloseArea())
	Endif

	BeginSql Alias "TRB1"
		SELECT SUM(C6_VALOR) C6_VALOR FROM %Table:SC6% SC6
		
		INNER JOIN %Table:SB1% SB1
		ON B1_FILIAL = %xFilial:SB1%
		AND B1_COD = C6_PRODUTO
		AND SB1.%NotDel%

		WHERE C6_FILIAL = %xFilial:SC6%
		AND C6_NUM 		= %Exp:SC5->C5_NUM%
		AND SC6.%NotDel%
	EndSql	

	cHtml+='	<span style="font-weight: bold;"><big><span
	cHtml+='	style="font-family: Calibri;">Valor Total: </span></big></span></small><span
	cHtml+='	style="font-weight: bold; font-family: Calibri;"><span
	cHtml+='	style="color: rgb(51, 102, 255);">'+Transform( TRB1->C6_VALOR,"@E 999,999,999.99")+'</span></span></div>
	cHtml+='	</td>
	cHtml+='	</tr>
	cHtml+='	</tbody>
	cHtml+='	</table>
	cHtml+='	<br>
	cHtml+='	<big><big></big></big>
	cHtml+='	<hr style="width: 100%; height: 2px;">
	cHtml+='	<table style="text-align: left; width: 100%; height: 66px;"
	cHtml+='	border="1" cellpadding="0" cellspacing="0">
	cHtml+='	<tbody>
	cHtml+='	<tr>
	cHtml+='	<td
	cHtml+='	style="color: rgb(255, 255, 255); font-weight: bold; background-color: rgb(0, 0, 0); width: 76px; text-align: center; font-family: Calibri;">Item</td>
	cHtml+='	<td
	cHtml+='	style="background-color: rgb(0, 0, 0); color: rgb(255, 255, 255); font-weight: bold; width: 395px; text-align: center; font-family: Calibri;">Produto</td>
	cHtml+='	<td
	cHtml+='	style="background-color: rgb(0, 0, 0); color: rgb(255, 255, 255); font-weight: bold; width: 184px; text-align: center; font-family: Calibri;"><small>Qtde</small></td>
	cHtml+='	<td
	cHtml+='	style="background-color: rgb(0, 0, 0); color: rgb(255, 255, 255); font-weight: bold; width: 258px; text-align: center; font-family: Calibri;">Pre&ccedil;o</td>
	cHtml+='	<td
	cHtml+='	style="background-color: rgb(0, 0, 0); color: rgb(255, 255, 255); font-weight: bold; width: 261px; text-align: center; font-family: Calibri;">Total</td>
	cHtml+='	<td
	cHtml+='	style="background-color: rgb(0, 0, 0); color: rgb(255, 255, 255); font-weight: bold; width: 221px; text-align: center; font-family: Calibri;">Entrega</td>
	cHtml+='	</tr>

	If Select("TRB1") > 0
		TRB1->(DbCloseArea())
	Endif

	BeginSql Alias "TRB1"
		SELECT * FROM %Table:SC6% SC6
		
		INNER JOIN %Table:SB1% SB1
		ON B1_FILIAL = %xFilial:SB1%
		AND B1_COD = C6_PRODUTO
		AND SB1.%NotDel%

		WHERE C6_FILIAL = %xFilial:SC6%
		AND C6_NUM 		= %Exp:SC5->C5_NUM%
		AND SC6.%NotDel%
	EndSql	
	
	While TRB1->(!Eof())

		cHtml+='	<tr>
		cHtml+='	<td
		cHtml+='	style="width: 76px; text-align: center; font-family: Calibri; font-weight: bold; color: rgb(51, 102, 255);">'+TRB1->C6_ITEM+'</td>
		cHtml+='	<td
		cHtml+='	style="width: 395px; text-align: center; font-family: Calibri; font-weight: bold; color: rgb(51, 102, 255);"><small>'+Alltrim(TRB1->B1_COD)+'-'+Alltrim(TRB1->B1_DESC)+'</small></td>
		cHtml+='	<td
		cHtml+='	style="width: 184px; text-align: right; font-family: Calibri; font-weight: bold; color: rgb(51, 102, 255);"><small>'+Transform( TRB1->C6_QTDVEN,"@E 999,999,999.99")+'</small></td>
		cHtml+='	<td
		cHtml+='	style="width: 258px; text-align: right; font-family: Calibri; font-weight: bold; color: rgb(51, 102, 255);"><small>'+Transform( TRB1->C6_PRCVEN,"@E 999,999,999.99")+'</small></td>
		cHtml+='	<td
		cHtml+='	style="width: 261px; text-align: right; font-family: Calibri; font-weight: bold; color: rgb(51, 102, 255);"><small>'+Transform( TRB1->C6_VALOR,"@E 999,999,999.99")+'</small></td>
		cHtml+='	<td
		cHtml+='	style="width: 221px; text-align: center; font-family: Calibri; font-weight: bold; color: rgb(51, 102, 255);"><small>'+DTOC(STOD(TRB1->C6_ENTREG))+'</small></td>
		cHtml+='	</tr>
		cHtml+='	<tr>
		cHtml+='	</tr>

		nTotal+= TRB1->C6_VALOR
		TRB1->(DbSkip())
	EndDo	

	cHtml+='	<tr>
	cHtml+='	<td
	cHtml+='	style="width: 76px; text-align: center; font-family: Calibri; font-weight: bold; color: rgb(255, 0, 0);"><small>TOTAL</small></td>
	cHtml+='	<td
	cHtml+='	style="width: 395px; text-align: center; font-family: Calibri; font-weight: bold; color: rgb(255, 0, 0);"><small></small></td>
	cHtml+='	<td
	cHtml+='	style="width: 184px; text-align: right; font-family: Calibri; font-weight: bold; color: rgb(255, 0, 0);"><small></small></td>
	cHtml+='	<td
	cHtml+='	style="width: 258px; text-align: right; font-family: Calibri; font-weight: bold; color: rgb(255, 0, 0);"><small></small></td>
	cHtml+='	<td
	cHtml+='	style="width: 261px; text-align: right; font-family: Calibri; font-weight: bold; color: rgb(255, 0, 0);"><small>'+Transform(nTotal,"@E 999,999,999.99")+'</small></td>
	cHtml+='	<td
	cHtml+='	style="width: 221px; text-align: center; font-family: Calibri; font-weight: bold; color: rgb(255, 0, 0);"><small></small></td>
	cHtml+='	</tr>

	cHtml+='	<tr>
	cHtml+='	</tr>
	cHtml+='	</tbody>
	cHtml+='	</table>
	cHtml+='	<big></big><br>
	cHtml+='	<div style="text-align: center;"><span
	cHtml+='	style="font-style: normal; font-weight: 400; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; color: rgb(0, 0, 0); font-size: 10.8333px; line-height: normal; float: none; background-color: rgb(255, 255, 255); font-family: Arial; display: inline ! important;"><br>
	cHtml+='	E-mail enviado automaticamente pelo ERP TOTVS Protheus - DPR
	cHtml+='	TELECOMUNICA&Ccedil;&Otilde;ES<br>
	cHtml+='	<br
	cHtml+='	style="font-style: normal; font-weight: 400; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; color: rgb(0, 0, 0); font-size: 10.8333px; line-height: normal; background-color: rgb(255, 255, 255); font-family: Arial;">
	cHtml+='	</span> <font
	cHtml+='	style="font-style: normal; font-weight: 400; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; color: rgb(0, 0, 0); line-height: normal; background-color: rgb(255, 255, 255); font-family: Arial;"
	cHtml+='	face="Tahoma" size="2"><small><small>Importante:Essa
	cHtml+='	&eacute; uma mensagem autom&aacute;tica. Por
	cHtml+='	favor,n&atilde;o responda.</small></small></font><br>
	cHtml+='	</div>
	cHtml+='	</body>
	cHtml+='	</html>

	U_DPRXMAIL(cHtml,cAnexo,cTitulo+" - Data/Hora - "+DTOC(DATE())+" / "+Left(Time(),5),cTo)

Return()

/*
Caio Pereira
23/10/25
Envia email para credito caso o pedido fique bloqueado.
*/
Static Function DPRMAILCR(cCliente,cLoja,nValor,nMoeda,cCondPg,cMoeda)
	
	Local cHtml			:= ""

	Local cAnexo		:= ""
	Local cTo			:= GetMv("DP_FATB0B",,"debora.oliveira@dpr.com.br;eunice.leles@dpr.com.br;luciano.buck@dpr.com.br")
	Local cTitulo		:= "Notificação - DPR Telecomunicações - Bloqueio de crédito Pedido de Venda "+SC5->C5_NUM

    Default cCliente    := "185654"
    Default cLoja       := "01"
    Default nMoeda      := 1
    Default nValor      := 1    
    Default cCondPg     := ""
    Default cMoeda      := ""

    cTo	+= ";"+Alltrim(Posicione("SA3",1,xFilial("SA3") + SC5->C5_VEND1,"A3_EMAIL"))
	
    cHtml+='    <!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN">
    cHtml+='    <html>
    cHtml+='    <head>
    cHtml+='    <meta content="text/html; charset=ISO-8859-1"
    cHtml+='    http-equiv="content-type">
    cHtml+='    <title>Modelo</title>
    cHtml+='    </head>
    cHtml+='    <body>
    cHtml+='    <table style="text-align: left; width: 100%; font-family: Arial;"
    cHtml+='    border="0" cellpadding="0" cellspacing="0">
    cHtml+='    <tbody>
    cHtml+='    <tr>
    cHtml+='    <td style="width: 876px; text-align: center;"><span
    cHtml+='    style="color: rgb(34, 34, 34); font-size: 18.432px; font-style: normal; font-weight: 700; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; background-color: rgb(255, 255, 255); display: inline ! important; float: none;">Informativo
    cHtml+='    Financeiro - Exclusivo<span>&nbsp;</span></span><span
    cHtml+='    style="font-size: 18.432px; font-style: normal; font-weight: 700; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; color: rgb(51, 51, 255);">DPR
    cHtml+='    TELECOMUNICA&Ccedil;&Otilde;ES</span></td>
    cHtml+='    </tr>
    cHtml+='    </tbody>
    cHtml+='    </table>
    cHtml+='    <br>
    cHtml+='    <hr style="width: 100%; height: 2px;"><br>
    cHtml+='    <table
    cHtml+='    style="width: 100%; text-align: left; margin-left: auto; margin-right: 0px; font-family: Tahoma;"
    cHtml+='    border="0" cellpadding="0" cellspacing="0">
    cHtml+='    <tbody>
    cHtml+='    <tr>
    cHtml+='    <td style="width: 100%;">
    cHtml+='    <div style="text-align: left;"> </div>
    cHtml+='    <div style="text-align: center;">
    cHtml+='    <div style="text-align: left;"><big><big><big> Segue observação do vendedor - Sem Observação.</big></big></big></div>
    cHtml+='    <div style="font-weight: bold; text-align: left;"><small><span
    cHtml+='    style="text-decoration: underline;"></span></small></div>
    cHtml+='    </div>
    cHtml+='    <div style="text-align: center;"> </div>
    cHtml+='    </td>
    cHtml+='    </tr>
    cHtml+='    </tbody>
    cHtml+='    </table>
    cHtml+='    <br>
    cHtml+='    <table style="text-align: left; width: 100%; height: 5%;"
    cHtml+='    border="1" cellpadding="0" cellspacing="0">
    cHtml+='    <tbody>
    cHtml+='    <tr>
    cHtml+='    <td
    cHtml+='    style="width: 119px; background-color: rgb(0, 0, 0); color: rgb(255, 255, 255); font-family: Arial; font-weight: bold;"><big>Pedido</big></td>
    cHtml+='    <td
    cHtml+='    style="background-color: rgb(0, 0, 0); color: rgb(255, 255, 255); font-family: Arial; font-weight: bold; width: 75px;"><big>Cliente</big></td>
    cHtml+='    <td
    cHtml+='    style="background-color: rgb(0, 0, 0); color: rgb(255, 255, 255); font-family: Arial; font-weight: bold; width: 75px;"><big>Cond Pagto</big></td>
    cHtml+='    <td
    cHtml+='    style="color: rgb(255, 255, 255); font-family: Arial; font-weight: bold; width: 189px; background-color: rgb(0, 0, 0);"><big>Valor</big></td>
    cHtml+='    <td
    cHtml+='    style="color: rgb(255, 255, 255); font-family: Arial; font-weight: bold; width: 189px; background-color: rgb(0, 0, 0);"><big>Moeda</big></td>    
    cHtml+='    </tr>
    cHtml+='    <tr>
    cHtml+='    <td>'+SC5->C5_FILIAL+'-'+SC5->C5_NUM+'</td>
    cHtml+='    <td>'+cCliente+'-'+cLoja+'-'+Alltrim(Posicione("SA1",1,xFilial("SA1")+cCliente+cLoja,"A1_NREDUZ"))+'</td>
    cHtml+='    <td>'+cCondPg+'-'+Alltrim(Posicione("SE4",1,xFilial("SE4")+cCondPg,"E4_DESCRI"))+'</td>
    cHtml+='    <td>'+Transform(nValor,PesqPict("SF2","F2_VALBRUT"))+'</td>
    cHtml+='    <td>'+cMoeda+'</td>
    cHtml+='    </tr>
    cHtml+='    </tbody>
    cHtml+='    </table>
    cHtml+='    <big><br>
    cHtml+='    </big>
    cHtml+='    <div style="text-align: center;"><br>
    cHtml+='    <span
    cHtml+='    style="font-style: normal; font-weight: 400; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; color: rgb(0, 0, 0); font-size: 10.8333px; line-height: normal; float: none; background-color: rgb(255, 255, 255); font-family: Arial; display: inline ! important;"><br>
    cHtml+='    E-mail
    cHtml+='    enviado automaticamente pelo ERP TOTVS Microsiga Protheus - DPR</span><br
    cHtml+='    style="font-style: normal; font-weight: 400; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; color: rgb(0, 0, 0); font-size: 10.8333px; line-height: normal; background-color: rgb(255, 255, 255); font-family: Arial;">
    cHtml+='    <font
    cHtml+='    style="font-style: normal; font-weight: 400; letter-spacing: normal; orphans: 2; text-align: center; text-indent: 0px; text-transform: none; white-space: normal; widows: 2; word-spacing: 0px; color: rgb(0, 0, 0); line-height: normal; background-color: rgb(255, 255, 255); font-family: Arial;"
    cHtml+='    face="Tahoma" size="2"><small><small>Importante:Essa&eacute;
    cHtml+='    umamensagem autom&aacute;tica. Por favor,n&atilde;o responda.</small></small></font><br>
    cHtml+='    </div>
    cHtml+='    </body>
    cHtml+='    </html>

	U_DPRXMAIL(cHtml,cAnexo,cTitulo+" - Data/Hora - "+DTOC(DATE())+" / "+Left(Time(),5),cTo)

Return()
