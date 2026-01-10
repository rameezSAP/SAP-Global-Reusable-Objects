*&---------------------------------------------------------------------*
*& Report ZFI_FS_REPORT
*&---------------------------------------------------------------------*
*&  Developed By: Muhammad Rameez - QBS Co.
*&  Initial Verison: 05 November 2025
*&  Purpose: FI - Financial Statements Reports
*&---------------------------------------------------------------------*
report ZFI_FS_REPORT.

tables: GLT0.

types: begin of ST_FINAL,
         ABBR            type ZDE_ABBR,
         ABBR_TEXT       type ZDE_ABBR_TEXT,
         GL              type SAKNR,
         GL_TEXT         type TXT50_SKAT,
         FKBER           type FKBER_SHORT,
         KOSTL           type KOSTL,
         KTEXT           type KLTXT,
         PRCTR           type PRCTR,
         LTEXT           type LTEXT,
         JAN             type FINS_VHCUR12,
         FEB             type FINS_VHCUR12,
         MAR             type FINS_VHCUR12,
         APR             type FINS_VHCUR12,
         MAY             type FINS_VHCUR12,
         JUN             type FINS_VHCUR12,
         JUL             type FINS_VHCUR12,
         AUG             type FINS_VHCUR12,
         SEP             type FINS_VHCUR12,
         OCT             type FINS_VHCUR12,
         NOV             type FINS_VHCUR12,
         DEC             type FINS_VHCUR12,
         ACTUALS_YTD     type FINS_VHCUR12,

         JANC            type FINS_VHCUR12,
         FEBC            type FINS_VHCUR12,
         MARC            type FINS_VHCUR12,
         APRC            type FINS_VHCUR12,
         MAYC            type FINS_VHCUR12,
         JUNC            type FINS_VHCUR12,
         JULC            type FINS_VHCUR12,
         AUGC            type FINS_VHCUR12,
         SEPC            type FINS_VHCUR12,
         OCTC            type FINS_VHCUR12,
         NOVC            type FINS_VHCUR12,
         DECC            type FINS_VHCUR12,
         ACTUALS_YTDC    type FINS_VHCUR12,

         HEADER_SUBTOTAL type XFELD,

         AMOUNT          type FINS_VHCUR12,

         BAL_CARRY_FWD TYPE FINS_VHCUR12,
         BAL_CARRY_FWD_C TYPE FINS_VHCUR12,
       end of ST_FINAL.

data: IT_FINAL_H type standard table of ST_FINAL.
data: IT_FINAL_I type standard table of ST_FINAL.
data: IT_FINAL_CP type standard table of ST_FINAL.
data: IT_FINAL_CC type standard table of ST_FINAL.
data: IT_FINAL_PC type standard table of ST_FINAL.
data: IT_FINAL type standard table of ST_FINAL.

types: LTR_ABBR type standard table of ZDE_ABBR.

data: GR_TREE   type ref to CL_SALV_TREE.

types: begin of TY_MONTH_MAP,
         PERIOD type GLT0-RPMAX, " Period number (001 to 012)
         FIELD  type FIELDNAME,   " Corresponding field name (JAN, FEB, etc.)
         FIELDC type FIELDNAME,
       end of TY_MONTH_MAP.
data: LT_MONTH_MAP type standard table of TY_MONTH_MAP.

selection-screen begin of block B1 with frame title text-000.
  parameters: P_BUKRS type BUKRS default '2900' obligatory,
              P_GJAHR type GJAHR default SY-DATUM+0(4) obligatory.

  select-options: S_PERIOD for GLT0-RPMAX no-extension obligatory.

  selection-screen skip 1.
  parameters: P_COMPAR as checkbox modif id COM user-command U_COM.

  parameters: P_CGJAHR type GJAHR modif id COS.
  select-options: S_CPER for GLT0-RPMAX no-extension modif id COS.

*  PARAMETERS: p_per TYPE glt0-rpmax MODIF ID PRO,
*              p_cper TYPE glt0-rpmax MODIF ID PRO.

selection-screen end of block B1.

selection-screen begin of block B3 with frame title text-002.

  selection-screen begin of line.
    parameters: R_PER radiobutton group OUTP default 'X' user-command U_PRO.
    selection-screen comment 5(15) for field R_PER.
    parameters: R_PRO radiobutton group OUTP.
    selection-screen comment 30(20) for field R_PRO .
    parameters: R_STA radiobutton group OUTP.
    selection-screen comment 60(20) for field R_STA.
  selection-screen end of line.

  selection-screen skip 1.
  parameters: R_DET radiobutton group SEG default 'X' modif id SEG,
              R_CON radiobutton group SEG modif id SEG.

selection-screen end of block B3.

selection-screen begin of block B5 with frame title text-004.
  parameters: R_MON radiobutton group EXEC default 'X' modif id PRO,
              R_YTD radiobutton group EXEC modif id PRO.
selection-screen end of block B5.

selection-screen begin of block B4 with frame title text-003.
  parameters: P_1000 as checkbox modif id COM.
selection-screen end of block B4.

selection-screen begin of block B2 with frame title text-001.
  parameters: R_PNL radiobutton group R1 default 'X' user-command U_RPT,
              R_BAL radiobutton group R1,
              R_CFL radiobutton group R1.
selection-screen end of block B2.

include: ZFI_FS_REPORT_LCL.

initialization.
  S_PERIOD-SIGN = 'I'.
  S_PERIOD-OPTION = 'EQ'.
  S_PERIOD-LOW = '1'.
  S_PERIOD-HIGH = '12'.
  append S_PERIOD.

* Populate the mapping table
  LT_MONTH_MAP = value #(
    ( PERIOD = '001' FIELD = 'JAN' FIELDC = 'JANC' )
    ( PERIOD = '002' FIELD = 'FEB' FIELDC = 'FEBC' )
    ( PERIOD = '003' FIELD = 'MAR' FIELDC = 'MARC' )
    ( PERIOD = '004' FIELD = 'APR' FIELDC = 'APRC' )
    ( PERIOD = '005' FIELD = 'MAY' FIELDC = 'MAYC' )
    ( PERIOD = '006' FIELD = 'JUN' FIELDC = 'JUNC' )
    ( PERIOD = '007' FIELD = 'JUL' FIELDC = 'JULC' )
    ( PERIOD = '008' FIELD = 'AUG' FIELDC = 'AUGC' )
    ( PERIOD = '009' FIELD = 'SEP' FIELDC = 'SEPC' )
    ( PERIOD = '010' FIELD = 'OCT' FIELDC = 'OCTC' )
    ( PERIOD = '011' FIELD = 'NOV' FIELDC = 'NOVC' )
    ( PERIOD = '012' FIELD = 'DEC' FIELDC = 'DECC' )
  ).

at selection-screen output.
  if R_PNL eq 'X' or R_BAL = 'X'.
    loop at screen.
      case SCREEN-GROUP1.
        when 'COM' or 'COS' or 'SEG'.
          SCREEN-ACTIVE = 1.
          if SCREEN-NAME = 'S_CPER-LOW'.
            SCREEN-REQUIRED = 1.
          endif.
      endcase.
      modify screen.
    endloop.
  else.
    loop at screen.
      case SCREEN-GROUP1.
        when 'COM' or 'COS' or 'SEG'.
          SCREEN-ACTIVE = 0.
          if SCREEN-NAME = 'S_CPER-LOW'.
            SCREEN-REQUIRED = 0.
          endif.
      endcase.
      modify screen.
    endloop.
  endif.

  if P_COMPAR eq 'X'.
    loop at screen.
      case SCREEN-GROUP1.
        when 'COS'.
          SCREEN-ACTIVE = 1.
      endcase.
      modify screen.
    endloop.
  else.
    loop at screen.
      case SCREEN-GROUP1.
        when 'COS'.
          SCREEN-ACTIVE = 0.
      endcase.
      modify screen.
    endloop.
  endif.

  if R_PRO eq 'X'.
    loop at screen.
      case SCREEN-GROUP1.
        when 'PRO'.
          SCREEN-ACTIVE = 1.
      endcase.

      if SCREEN-NAME = 'S_PERIOD-HIGH' or SCREEN-NAME = 'S_CPER-HIGH'.
        SCREEN-INPUT = 0.
        clear: S_PERIOD-HIGH.
        S_PERIOD-OPTION = 'EQ'.
        modify S_PERIOD index 1.
      endif.

      modify screen.
    endloop.
  else.
    loop at screen.
      case SCREEN-GROUP1.
        when 'PRO'.
          SCREEN-ACTIVE = 0.
      endcase.

      if SCREEN-NAME = 'S_PERIOD-HIGH' or SCREEN-NAME = 'S_CPER-HIGH'.
        SCREEN-INPUT = 1.
      endif.

      modify screen.
    endloop.
  endif.

at selection-screen.

start-of-selection.
  perform GET_DATA.
  if P_1000 eq 'X'.
    perform BUILD_AMOUNT_IN_THOUSAND.
  endif.

end-of-selection.
  if R_PRO = 'X' and ( R_PNL eq 'X' ).
    perform DISP_DATA_PC.   "" profit center wise
  elseif R_PER = 'X' OR r_sta EQ 'X'.
    perform DISP_DATA.
  endif.

*&---------------------------------------------------------------------*
*& Form get_data
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
form GET_DATA .

  break HNAEEM_EXT.

  if S_PERIOD-HIGH is initial.
    S_PERIOD-OPTION = 'EQ'.
    S_PERIOD-HIGH = S_PERIOD-LOW.
    modify S_PERIOD index 1.
  endif.

  if S_CPER-HIGH is initial.
    S_CPER-HIGH = S_CPER-LOW.
    modify S_CPER index 1.
  endif.

  if R_YTD = 'X'.
    S_PERIOD-HIGH = S_PERIOD-LOW.
    S_PERIOD-LOW = '1'.
    S_PERIOD-OPTION = 'BT'.
    modify S_PERIOD index 1.

    if P_COMPAR eq 'X'.
      S_CPER-HIGH = S_CPER-LOW.
      S_CPER-LOW = '1'.
      S_CPER-OPTION = 'BT'.
      modify S_CPER index 1.
    endif.
  endif.

  types: LTR_GL type range of SAKNR.
  case 'X'.
    when R_PNL.
      data(L_RPT_TYPE) = CONV zde_rpt_type( 'PNL' ).
    when R_BAL.
      L_RPT_TYPE = 'BAL'.
    when R_CFL.
      L_RPT_TYPE = 'CFL'.
  endcase.

  IF R_STA EQ 'X'.
    l_rpt_type = l_rpt_type && 'ST'.
  ENDIF.

  select * from ZFI_RPT_GL_ABBR where RPT_TYPE = @L_RPT_TYPE into table @data(LT_ABBR).
  if SY-SUBRC = 0.
    select * from ZFI_RPT_LAYO where RPT_TYPE = @L_RPT_TYPE order by LAYOUT_LEVEL ascending into table @data(LT_RPT_LAYO).

    select * from ZFI_ABBR_CALC for all entries in @LT_RPT_LAYO where ABBR = @LT_RPT_LAYO-ABBR AND rpt_type = @l_rpt_type into table @data(LT_ABBR_CALC).
    SORT lt_abbr_calc BY abbr seq_no.

    data(R_GL_GLT0) = value LTR_GL( for AB in LT_ABBR
*                                where ( ( ABBR ne 'MAS' and ABBR ne 'MAO' and ABBR ne 'MCC' and ABBR ne 'MCO' ) and GL_FROM is not initial )
                                where ( GL_FROM is not initial AND FKBER IS INITIAL )
                                ( SIGN = 'I'
                                  OPTION = cond #( when AB-GL_TO is not initial then 'BT' else 'EQ' )
                                  LOW = AB-GL_FROM
                                  HIGH = cond #( when AB-GL_TO is not initial then AB-GL_TO else '' )
                                )
                              ).

    data(R_GL_BSEG) = value LTR_GL( for AB in LT_ABBR
*                                where ( ( ABBR eq 'MAS' or ABBR eq 'MAO' or ABBR eq 'MCC' or ABBR eq 'MCO' ) and GL_FROM is not initial AND FKBER IS NOT INITIAL )
                                where ( GL_FROM is not initial AND FKBER IS NOT INITIAL )
                                ( SIGN = 'I'
                                  OPTION = cond #( when AB-GL_TO is not initial then 'BT' else 'EQ' )
                                  LOW = AB-GL_FROM
                                  HIGH = cond #( when AB-GL_TO is not initial then AB-GL_TO else '' )
                                )
                              ).

*----------------- get current fiscal year data - GLT0 -------------------- **
    select
       from V_GLT0 left outer join ZFI_RPT_GL_ABBR as T2 on V_GLT0~RACCT >= T2~GL_FROM and V_GLT0~RACCT <= T2~GL_TO and T2~GL_TO is not null
*                   LEFT OUTER JOIN zfi_rpt_gl_abbr AS t3 ON v_glt0~racct = t3~gl_from AND t3~gl_to IS NULL
                   left outer join ZFI_RPT_GL_ABBR as T3 on T3~GL_FROM = V_GLT0~RACCT and T3~GL_TO is initial
      fields distinct RLDNR, RRCTY, RVERS, BUKRS, RYEAR, RACCT, RBUSA, RTCUR, DRCRK, RPMAX, HSL01, HSL02,HSL03,HSL04,HSL05,HSL06,HSL07,HSL08,HSL09,HSL10,HSL11,HSL12,hslvt,
      case when T2~ABBR is not null then T2~ABBR
*           WHEN t3~abbr IS NOT NULL THEN t3~abbr
           when T3~ABBR is not initial then T3~ABBR
*      ELSE ' '
      end as ABBR
      where BUKRS = @P_BUKRS
      and   RYEAR = @P_GJAHR
      and   RACCT in @R_GL_GLT0
      and   T2~RPT_TYPE = @L_RPT_TYPE
      into table @data(LT_GLT0).
    if SY-SUBRC = 0.
      data(LT_TEMP_GLT0) = LT_GLT0[].
    endif.

*-------------- get comparison fiscal year data - GLT0 ---------------------- **
    select
       from V_GLT0 left outer join ZFI_RPT_GL_ABBR as T2 on V_GLT0~RACCT >= T2~GL_FROM and V_GLT0~RACCT <= T2~GL_TO and T2~GL_TO is not null
                   left outer join ZFI_RPT_GL_ABBR as T3 on T3~GL_FROM = V_GLT0~RACCT and T3~GL_TO is initial
      fields distinct RLDNR, RRCTY, RVERS, BUKRS, RYEAR, RACCT, RBUSA, RTCUR, DRCRK, RPMAX, HSL01, HSL02,HSL03,HSL04,HSL05,HSL06,HSL07,HSL08,HSL09,HSL10,HSL11,HSL12,hslvt,
      case when T2~ABBR is not null then T2~ABBR
           when T3~ABBR is not initial then T3~ABBR
      end as ABBR
      where BUKRS = @P_BUKRS
      and   RYEAR = @P_CGJAHR
      and   RACCT in @R_GL_GLT0
      and   T2~RPT_TYPE = @L_RPT_TYPE
      into table @data(LT_GLT0_C).
    if SY-SUBRC = 0.
      append lines of LT_GLT0_C to LT_TEMP_GLT0.
    endif.

***--------------- Distinct Data GLT0 -----------------------------**
    if LT_TEMP_GLT0[] is not initial.
      select * from SKAT for all entries in @LT_TEMP_GLT0
        where SAKNR = @LT_TEMP_GLT0-RACCT
        and   SPRAS = 'E'
        into table @data(LT_SKAT).
      sort LT_TEMP_GLT0 by RACCT ABBR.
      delete adjacent duplicates from LT_TEMP_GLT0 comparing RACCT ABBR.
    endif.

    if R_GL_BSEG[] is not initial.

**------------ Current Year BSEG - Func Area 1200 & 1400 Data ------------------ **
      """"""""""""""""""""""" BSEG data model converted to ACDOCA """""""""""""""""""""""""""""""
*      SELECT FROM bseg LEFT OUTER JOIN zfi_rpt_gl_abbr AS t2 ON bseg~hkont >= t2~gl_from AND bseg~hkont <= t2~gl_to AND t2~gl_to IS NOT NULL
*                       LEFT OUTER JOIN zfi_rpt_gl_abbr AS t3 ON bseg~hkont = t3~gl_from AND t3~gl_to IS NULL
*        FIELDS DISTINCT bukrs, belnr, gjahr, buzei, h_monat, bseg~fkber, hkont, dmbtr, shkzg,
*        CASE WHEN t2~abbr IS NOT NULL THEN t2~abbr
*             WHEN t3~abbr IS NOT NULL THEN t3~abbr
*        ELSE ' '
*        END AS abbr
*        WHERE bukrs = @p_bukrs
*        AND   gjahr = @p_gjahr
*        AND   hkont IN @r_gl_bseg
*        AND   t2~fkber = '1200'
*        AND   bseg~fkber = '1200'
*        INTO TABLE @DATA(lt_bseg).
*
*      SELECT FROM bseg LEFT OUTER JOIN zfi_rpt_gl_abbr AS t2 ON bseg~hkont >= t2~gl_from AND bseg~hkont <= t2~gl_to AND t2~gl_to IS NOT NULL
*                       LEFT OUTER JOIN zfi_rpt_gl_abbr AS t3 ON bseg~hkont = t3~gl_from AND t3~gl_to IS NULL
*        FIELDS DISTINCT bukrs, belnr, gjahr, buzei, h_monat, bseg~fkber, hkont, dmbtr, shkzg,
*        CASE WHEN t2~abbr IS NOT NULL THEN t2~abbr
*             WHEN t3~abbr IS NOT NULL THEN t3~abbr
*        ELSE ' '
*        END AS abbr
*        WHERE bukrs = @p_bukrs
*        AND   gjahr = @p_gjahr
*        AND   hkont IN @r_gl_bseg
*        AND   t2~fkber = '1400'
*        AND   bseg~fkber = '1400'
*        APPENDING TABLE @lt_bseg.
*
*      IF lt_bseg[] IS NOT INITIAL.
*        DATA(lt_temp_bseg) = lt_bseg[].
*      ENDIF.
      """"""""""""""""""""""" BSEG data model converted to ACDOCA """""""""""""""""""""""""""""""

      select from ACDOCA as T1 left outer join ZFI_RPT_GL_ABBR as T2 on T1~RACCT >= T2~GL_FROM and T1~RACCT <= T2~GL_TO and T2~GL_TO is not null
                       left outer join ZFI_RPT_GL_ABBR as T3 on T1~RACCT = T3~GL_FROM and T3~GL_TO is null
        fields distinct RBUKRS as BUKRS, BELNR, GJAHR, BUZEI, POPER as H_MONAT, T1~RFAREA as FKBER, RACCT as HKONT, HSL as DMBTR, DRCRK as SHKZG, DOCLN,
        case when T2~ABBR is not null then T2~ABBR
             when T3~ABBR is not null then T3~ABBR
        else ' '
        end as ABBR
        where RBUKRS = @P_BUKRS
        and   GJAHR = @P_GJAHR
        and   RACCT in @R_GL_BSEG
        and   T2~FKBER = '1200'
        and   T1~RFAREA = '1200'
        AND   t2~RPT_TYPE = @l_rpt_type
        into table @data(LT_BSEG).

      select from ACDOCA as T1 left outer join ZFI_RPT_GL_ABBR as T2 on T1~RACCT >= T2~GL_FROM and T1~RACCT <= T2~GL_TO and T2~GL_TO is not null
                       left outer join ZFI_RPT_GL_ABBR as T3 on T1~RACCT = T3~GL_FROM and T3~GL_TO is null
        fields distinct RBUKRS as BUKRS, BELNR, GJAHR, BUZEI, POPER as H_MONAT, T1~RFAREA as FKBER, RACCT as HKONT, HSL as DMBTR, DRCRK as SHKZG, DOCLN,
        case when T2~ABBR is not null then T2~ABBR
             when T3~ABBR is not null then T3~ABBR
        else ' '
        end as ABBR
        where RBUKRS = @P_BUKRS
        and   GJAHR = @P_GJAHR
        and   RACCT in @R_GL_BSEG
        and   T2~FKBER = '1400'
        and   T1~RFAREA = '1400'
        AND   t2~RPT_TYPE = @l_rpt_type
        appending table @LT_BSEG.

      select from ACDOCA as T1 left outer join ZFI_RPT_GL_ABBR as T2 on T1~RACCT >= T2~GL_FROM and T1~RACCT <= T2~GL_TO and T2~GL_TO is not null
                       left outer join ZFI_RPT_GL_ABBR as T3 on T1~RACCT = T3~GL_FROM and T3~GL_TO is null
        fields distinct RBUKRS as BUKRS, BELNR, GJAHR, BUZEI, POPER as H_MONAT, T1~RFAREA as FKBER, RACCT as HKONT, HSL as DMBTR, DRCRK as SHKZG, DOCLN,
        case when T2~ABBR is not null then T2~ABBR
             when T3~ABBR is not null then T3~ABBR
        else ' '
        end as ABBR
        where RBUKRS = @P_BUKRS
        and   GJAHR = @P_GJAHR
        and   RACCT in @R_GL_BSEG
        and   T2~FKBER = '1300'
        and   T1~RFAREA = '1300'
        AND   t2~RPT_TYPE = @l_rpt_type
        appending table @LT_BSEG.

      if LT_BSEG[] is not initial.
        data(LT_TEMP_BSEG) = LT_BSEG[].
      endif.

**------------ Comparison Year BSEG - Func Area 1200 & 1400 Data ------------------ **
      """"""""""""""""""""""" BSEG data model converted to ACDOCA """""""""""""""""""""""""""""""
*      SELECT FROM bseg LEFT OUTER JOIN zfi_rpt_gl_abbr AS t2 ON bseg~hkont >= t2~gl_from AND bseg~hkont <= t2~gl_to AND t2~gl_to IS NOT NULL
*                       LEFT OUTER JOIN zfi_rpt_gl_abbr AS t3 ON bseg~hkont = t3~gl_from AND t3~gl_to IS NULL
*        FIELDS DISTINCT bukrs, belnr, gjahr, buzei, h_monat, bseg~fkber, hkont, dmbtr, shkzg,
*        CASE WHEN t2~abbr IS NOT NULL THEN t2~abbr
*             WHEN t3~abbr IS NOT NULL THEN t3~abbr
*        ELSE ' '
*        END AS abbr
*        WHERE bukrs = @p_bukrs
*        AND   gjahr = @p_cgjahr
*        AND   hkont IN @r_gl_bseg
*        AND   t2~fkber = '1200'
*        AND   bseg~fkber = '1200'
*        INTO TABLE @DATA(lt_bseg_c).
*
*      SELECT FROM bseg LEFT OUTER JOIN zfi_rpt_gl_abbr AS t2 ON bseg~hkont >= t2~gl_from AND bseg~hkont <= t2~gl_to AND t2~gl_to IS NOT NULL
*                       LEFT OUTER JOIN zfi_rpt_gl_abbr AS t3 ON bseg~hkont = t3~gl_from AND t3~gl_to IS NULL
*        FIELDS DISTINCT bukrs, belnr, gjahr, buzei, h_monat, bseg~fkber, hkont, dmbtr, shkzg,
*        CASE WHEN t2~abbr IS NOT NULL THEN t2~abbr
*             WHEN t3~abbr IS NOT NULL THEN t3~abbr
*        ELSE ' '
*        END AS abbr
*        WHERE bukrs = @p_bukrs
*        AND   gjahr = @p_cgjahr
*        AND   hkont IN @r_gl_bseg
*        AND   t2~fkber = '1400'
*        AND   bseg~fkber = '1400'
*        APPENDING TABLE @lt_bseg_c.
*      IF lt_bseg_c[] IS NOT INITIAL.
*        APPEND LINES OF lt_bseg_c TO lt_temp_bseg.
*      ENDIF.
      """"""""""""""""""""""" BSEG data model converted to ACDOCA """""""""""""""""""""""""""""""

      select from ACDOCA as T1 left outer join ZFI_RPT_GL_ABBR as T2 on T1~RACCT >= T2~GL_FROM and T1~RACCT <= T2~GL_TO and T2~GL_TO is not null
                       left outer join ZFI_RPT_GL_ABBR as T3 on T1~RACCT = T3~GL_FROM and T3~GL_TO is null
        fields distinct RBUKRS as BUKRS, BELNR, GJAHR, BUZEI, POPER as H_MONAT, T1~RFAREA as FKBER, RACCT as HKONT, HSL as DMBTR, DRCRK as SHKZG, DOCLN,
        case when T2~ABBR is not null then T2~ABBR
             when T3~ABBR is not null then T3~ABBR
        else ' '
        end as ABBR
        where RBUKRS = @P_BUKRS
        and   GJAHR = @P_CGJAHR
        and   RACCT in @R_GL_BSEG
        and   T2~FKBER = '1200'
        and   T1~RFAREA = '1200'
        AND   t2~RPT_TYPE = @l_rpt_type
        into table @data(LT_BSEG_C).

      select from ACDOCA as T1 left outer join ZFI_RPT_GL_ABBR as T2 on T1~RACCT >= T2~GL_FROM and T1~RACCT <= T2~GL_TO and T2~GL_TO is not null
                       left outer join ZFI_RPT_GL_ABBR as T3 on T1~RACCT = T3~GL_FROM and T3~GL_TO is null
        fields distinct RBUKRS as BUKRS, BELNR, GJAHR, BUZEI, POPER as H_MONAT, T1~RFAREA as FKBER, RACCT as HKONT, HSL as DMBTR, DRCRK as SHKZG, DOCLN,
        case when T2~ABBR is not null then T2~ABBR
             when T3~ABBR is not null then T3~ABBR
        else ' '
        end as ABBR
        where RBUKRS = @P_BUKRS
        and   GJAHR = @P_CGJAHR
        and   RACCT in @R_GL_BSEG
        and   T2~FKBER = '1400'
        and   T1~RFAREA = '1400'
        AND   t2~RPT_TYPE = @l_rpt_type
        appending table @LT_BSEG.

      select from ACDOCA as T1 left outer join ZFI_RPT_GL_ABBR as T2 on T1~RACCT >= T2~GL_FROM and T1~RACCT <= T2~GL_TO and T2~GL_TO is not null
                       left outer join ZFI_RPT_GL_ABBR as T3 on T1~RACCT = T3~GL_FROM and T3~GL_TO is null
        fields distinct RBUKRS as BUKRS, BELNR, GJAHR, BUZEI, POPER as H_MONAT, T1~RFAREA as FKBER, RACCT as HKONT, HSL as DMBTR, DRCRK as SHKZG, DOCLN,
        case when T2~ABBR is not null then T2~ABBR
             when T3~ABBR is not null then T3~ABBR
        else ' '
        end as ABBR
        where RBUKRS = @P_BUKRS
        and   GJAHR = @P_CGJAHR
        and   RACCT in @R_GL_BSEG
        and   T2~FKBER = '1300'
        and   T1~RFAREA = '1300'
        AND   t2~RPT_TYPE = @l_rpt_type
        appending table @LT_BSEG.

      if LT_BSEG_C[] is not initial.
        append lines of LT_BSEG_C to LT_TEMP_BSEG.
      endif.

    endif.

**------------ Distinct BSEG - Func Area 1200 & 1400 Data ------------------ **
    if LT_TEMP_BSEG[] is not initial.
      sort LT_TEMP_BSEG by HKONT ABBR.
      delete adjacent duplicates from LT_TEMP_BSEG comparing HKONT ABBR.

      select * from SKAT for all entries in @LT_TEMP_BSEG
        where SAKNR = @LT_TEMP_BSEG-HKONT
        and   SPRAS = 'E'
        appending table @LT_SKAT.
    endif.

**------------- Current Year Data for cost center & profit center -------------**

    """"""""""""""""""""""" BSEG data model converted to ACDOCA """""""""""""""""""""""""""""""
*    SELECT FROM bseg LEFT OUTER JOIN zfi_rpt_gl_abbr AS t2 ON bseg~hkont >= t2~gl_from AND bseg~hkont <= t2~gl_to AND t2~gl_to IS NOT NULL
*                     LEFT OUTER JOIN zfi_rpt_gl_abbr AS t3 ON bseg~hkont = t3~gl_from AND t3~gl_to IS INITIAL
*      FIELDS DISTINCT bukrs, belnr, gjahr, buzei, h_monat, bseg~fkber, hkont, dmbtr, shkzg, kostl, prctr,
*      CASE WHEN t2~abbr IS NOT NULL THEN t2~abbr
*           WHEN t3~abbr IS NOT INITIAL THEN t3~abbr
*      END AS abbr
*      WHERE bukrs = @p_bukrs
*      AND   gjahr = @p_gjahr
*      AND   hkont IN @r_gl_glt0
*      AND   t2~rpt_type = @l_rpt_type
*      INTO TABLE @DATA(lt_bseg_cp).
*
*    IF r_gl_bseg[] IS NOT INITIAL.
*      SELECT FROM bseg LEFT OUTER JOIN zfi_rpt_gl_abbr AS t2 ON bseg~hkont >= t2~gl_from AND bseg~hkont <= t2~gl_to AND t2~gl_to IS NOT NULL
*                       LEFT OUTER JOIN zfi_rpt_gl_abbr AS t3 ON bseg~hkont = t3~gl_from AND t3~gl_to IS INITIAL
*        FIELDS DISTINCT bukrs, belnr, gjahr, buzei, h_monat, bseg~fkber, hkont, dmbtr, shkzg, kostl, prctr,
*        CASE WHEN t2~abbr IS NOT NULL THEN t2~abbr
*             WHEN t3~abbr IS NOT INITIAL THEN t3~abbr
*        END AS abbr
*        WHERE bukrs = @p_bukrs
*        AND   gjahr = @p_gjahr
*        AND   hkont IN @r_gl_bseg
**      AND   bseg~fkber IN ( '1200', '1400' )
*        AND   t2~fkber = '1200'
*        AND   bseg~fkber = '1200'
*        APPENDING TABLE @lt_bseg_cp.
*
*      SELECT FROM bseg LEFT OUTER JOIN zfi_rpt_gl_abbr AS t2 ON bseg~hkont >= t2~gl_from AND bseg~hkont <= t2~gl_to AND t2~gl_to IS NOT NULL
*                       LEFT OUTER JOIN zfi_rpt_gl_abbr AS t3 ON bseg~hkont = t3~gl_from AND t3~gl_to IS INITIAL
*        FIELDS DISTINCT bukrs, belnr, gjahr, buzei, h_monat, bseg~fkber, hkont, dmbtr, shkzg, kostl, prctr,
*        CASE WHEN t2~abbr IS NOT NULL THEN t2~abbr
*             WHEN t3~abbr IS NOT INITIAL THEN t3~abbr
*        END AS abbr
*        WHERE bukrs = @p_bukrs
*        AND   gjahr = @p_gjahr
*        AND   hkont IN @r_gl_bseg
*        AND   t2~fkber = '1400'
*        AND   bseg~fkber = '1400'
*        APPENDING TABLE @lt_bseg_cp.
*    ENDIF.
*
*    IF lt_bseg_cp[] IS NOT INITIAL.
*      DATA(lt_temp_bs_cp) = lt_bseg_cp.
*      DATA(lt_temp_bs_cc) = lt_bseg_cp.
*      DATA(lt_temp_bs_pc) = lt_bseg_cp.
*    ENDIF.
    """"""""""""""""""""""" BSEG data model converted to ACDOCA """""""""""""""""""""""""""""""

    select from ACDOCA as T1 left outer join ZFI_RPT_GL_ABBR as T2 on T1~RACCT >= T2~GL_FROM and T1~RACCT <= T2~GL_TO and T2~GL_TO is not null
                     left outer join ZFI_RPT_GL_ABBR as T3 on T1~RACCT = T3~GL_FROM and T3~GL_TO is initial
      fields distinct RBUKRS as BUKRS, BELNR, GJAHR, BUZEI, POPER as H_MONAT, T1~RFAREA as FKBER, RACCT as HKONT, HSL as DMBTR, DRCRK as SHKZG,
                        RCNTR as KOSTL, PRCTR, DOCLN,
      case when T2~ABBR is not null then T2~ABBR
           when T3~ABBR is not initial then T3~ABBR
      else ' '
      end as ABBR
      where RBUKRS = @P_BUKRS
      and   GJAHR = @P_GJAHR
      and   RACCT in @R_GL_GLT0
      and   T2~RPT_TYPE = @L_RPT_TYPE
      into table @data(LT_BSEG_CP).

    if R_GL_BSEG[] is not initial.
      select from ACDOCA as T1 left outer join ZFI_RPT_GL_ABBR as T2 on T1~RACCT >= T2~GL_FROM and T1~RACCT <= T2~GL_TO and T2~GL_TO is not null
                       left outer join ZFI_RPT_GL_ABBR as T3 on T1~RACCT = T3~GL_FROM and T3~GL_TO is initial
        fields distinct RBUKRS as BUKRS, BELNR, GJAHR, BUZEI, POPER as H_MONAT, T1~RFAREA as FKBER, RACCT as HKONT, HSL as DMBTR, DRCRK as SHKZG,
                          RCNTR as KOSTL, PRCTR, DOCLN,
        case when T2~ABBR is not null then T2~ABBR
             when T3~ABBR is not initial then T3~ABBR
        else ' '
        end as ABBR
        where RBUKRS = @P_BUKRS
        and   GJAHR = @P_GJAHR
        and   RACCT in @R_GL_BSEG
        and   T2~FKBER = '1200'
        and   T1~RFAREA = '1200'
        AND   t2~RPT_TYPE = @l_rpt_type
        appending table @LT_BSEG_CP.

      select from ACDOCA as T1 left outer join ZFI_RPT_GL_ABBR as T2 on T1~RACCT >= T2~GL_FROM and T1~RACCT <= T2~GL_TO and T2~GL_TO is not null
                       left outer join ZFI_RPT_GL_ABBR as T3 on T1~RACCT = T3~GL_FROM and T3~GL_TO is initial
        fields distinct RBUKRS as BUKRS, BELNR, GJAHR, BUZEI, POPER as H_MONAT, T1~RFAREA as FKBER, RACCT as HKONT, HSL as DMBTR, DRCRK as SHKZG,
                          RCNTR as KOSTL, PRCTR, DOCLN,
        case when T2~ABBR is not null then T2~ABBR
             when T3~ABBR is not initial then T3~ABBR
        else ' '
        end as ABBR
        where RBUKRS = @P_BUKRS
        and   GJAHR = @P_GJAHR
        and   RACCT in @R_GL_BSEG
        and   T2~FKBER = '1400'
        and   T1~RFAREA = '1400'
        AND   t2~RPT_TYPE = @l_rpt_type
        appending table @LT_BSEG_CP.

      select from ACDOCA as T1 left outer join ZFI_RPT_GL_ABBR as T2 on T1~RACCT >= T2~GL_FROM and T1~RACCT <= T2~GL_TO and T2~GL_TO is not null
                       left outer join ZFI_RPT_GL_ABBR as T3 on T1~RACCT = T3~GL_FROM and T3~GL_TO is initial
        fields distinct RBUKRS as BUKRS, BELNR, GJAHR, BUZEI, POPER as H_MONAT, T1~RFAREA as FKBER, RACCT as HKONT, HSL as DMBTR, DRCRK as SHKZG,
                          RCNTR as KOSTL, PRCTR, DOCLN,
        case when T2~ABBR is not null then T2~ABBR
             when T3~ABBR is not initial then T3~ABBR
        else ' '
        end as ABBR
        where RBUKRS = @P_BUKRS
        and   GJAHR = @P_GJAHR
        and   RACCT in @R_GL_BSEG
        and   T2~FKBER = '1300'
        and   T1~RFAREA = '1300'
        AND   t2~RPT_TYPE = @l_rpt_type
        appending table @LT_BSEG_CP.
    endif.

    if LT_BSEG_CP[] is not initial.
      data(LT_TEMP_BS_CP) = LT_BSEG_CP.
      data(LT_TEMP_BS_CC) = LT_BSEG_CP.
      data(LT_TEMP_BS_PC) = LT_BSEG_CP.
    endif.


**------------- Comparison Year Data for cost center & profit center -------------**

    """"""""""""""""""""""" BSEG data model converted to ACDOCA """""""""""""""""""""""""""""""
*    select from BSEG left outer join ZFI_RPT_GL_ABBR as T2 on BSEG~HKONT >= T2~GL_FROM and BSEG~HKONT <= T2~GL_TO and T2~GL_TO is not null
*                     left outer join ZFI_RPT_GL_ABBR as T3 on BSEG~HKONT = T3~GL_FROM and T3~GL_TO is initial
*      fields distinct BUKRS, BELNR, GJAHR, BUZEI, H_MONAT, BSEG~FKBER, HKONT, DMBTR, SHKZG, KOSTL, PRCTR,
*      case when T2~ABBR is not null then T2~ABBR
*           when T3~ABBR is not initial then T3~ABBR
*      end as ABBR
*      where BUKRS = @P_BUKRS
*      and   GJAHR = @P_CGJAHR
*      and   HKONT in @R_GL_GLT0
*      and   T2~RPT_TYPE = @L_RPT_TYPE
*      into table @data(LT_BSEG_CP_C).
*
*    if R_GL_BSEG[] is not initial.
*      select from BSEG left outer join ZFI_RPT_GL_ABBR as T2 on BSEG~HKONT >= T2~GL_FROM and BSEG~HKONT <= T2~GL_TO and T2~GL_TO is not null
*                       left outer join ZFI_RPT_GL_ABBR as T3 on BSEG~HKONT = T3~GL_FROM and T3~GL_TO is initial
*        fields distinct BUKRS, BELNR, GJAHR, BUZEI, H_MONAT, BSEG~FKBER, HKONT, DMBTR, SHKZG, KOSTL, PRCTR,
*        case when T2~ABBR is not null then T2~ABBR
*             when T3~ABBR is not initial then T3~ABBR
*        end as ABBR
*        where BUKRS = @P_BUKRS
*        and   GJAHR = @P_CGJAHR
*        and   HKONT in @R_GL_BSEG
*        and   T2~FKBER = '1200'
*        and   BSEG~FKBER = '1200'
*        appending table @LT_BSEG_CP_C.
*
*      select from BSEG left outer join ZFI_RPT_GL_ABBR as T2 on BSEG~HKONT >= T2~GL_FROM and BSEG~HKONT <= T2~GL_TO and T2~GL_TO is not null
*                       left outer join ZFI_RPT_GL_ABBR as T3 on BSEG~HKONT = T3~GL_FROM and T3~GL_TO is initial
*        fields distinct BUKRS, BELNR, GJAHR, BUZEI, H_MONAT, BSEG~FKBER, HKONT, DMBTR, SHKZG, KOSTL, PRCTR,
*        case when T2~ABBR is not null then T2~ABBR
*             when T3~ABBR is not initial then T3~ABBR
*        end as ABBR
*        where BUKRS = @P_BUKRS
*        and   GJAHR = @P_CGJAHR
*        and   HKONT in @R_GL_BSEG
*        and   T2~FKBER = '1400'
*        and   BSEG~FKBER = '1400'
*        appending table @LT_BSEG_CP_C.
*    endif.
*
*    if LT_BSEG_CP_C[] is not initial.
*      append lines of LT_BSEG_CP_C to LT_TEMP_BS_CP.
*      append lines of LT_BSEG_CP_C to LT_TEMP_BS_CC.
*      append lines of LT_BSEG_CP_C to LT_TEMP_BS_PC.
*    endif.
    """"""""""""""""""""""" BSEG data model converted to ACDOCA """""""""""""""""""""""""""""""

    select from ACDOCA as T1 left outer join ZFI_RPT_GL_ABBR as T2 on T1~RACCT >= T2~GL_FROM and T1~RACCT <= T2~GL_TO and T2~GL_TO is not null
                     left outer join ZFI_RPT_GL_ABBR as T3 on T1~RACCT = T3~GL_FROM and T3~GL_TO is initial
      fields distinct RBUKRS as BUKRS, BELNR, GJAHR, BUZEI, POPER as H_MONAT, T1~RFAREA as FKBER, RACCT as HKONT, HSL as DMBTR, DRCRK as SHKZG,
                        RCNTR as KOSTL, PRCTR, DOCLN,
      case when T2~ABBR is not null then T2~ABBR
           when T3~ABBR is not initial then T3~ABBR
      else ' '
      end as ABBR
      where RBUKRS = @P_BUKRS
      and   GJAHR = @P_CGJAHR
      and   RACCT in @R_GL_GLT0
      and   T2~RPT_TYPE = @L_RPT_TYPE
      into table @data(LT_BSEG_CP_C).
    if R_GL_BSEG[] is not initial.
      select from ACDOCA as T1 left outer join ZFI_RPT_GL_ABBR as T2 on T1~RACCT >= T2~GL_FROM and T1~RACCT <= T2~GL_TO and T2~GL_TO is not null
                       left outer join ZFI_RPT_GL_ABBR as T3 on T1~RACCT = T3~GL_FROM and T3~GL_TO is initial
        fields distinct RBUKRS as BUKRS, BELNR, GJAHR, BUZEI, POPER as H_MONAT, T1~RFAREA as FKBER, RACCT as HKONT, HSL as DMBTR, DRCRK as SHKZG,
                          RCNTR as KOSTL, PRCTR, DOCLN,
        case when T2~ABBR is not null then T2~ABBR
             when T3~ABBR is not initial then T3~ABBR
        else ' '
        end as ABBR
        where RBUKRS = @P_BUKRS
        and   GJAHR = @P_CGJAHR
        and   RACCT in @R_GL_BSEG
        and   T2~FKBER = '1200'
        and   T1~RFAREA = '1200'
        AND   t2~RPT_TYPE = @l_rpt_type
        appending table @LT_BSEG_CP_C.

      select from ACDOCA as T1 left outer join ZFI_RPT_GL_ABBR as T2 on T1~RACCT >= T2~GL_FROM and T1~RACCT <= T2~GL_TO and T2~GL_TO is not null
                       left outer join ZFI_RPT_GL_ABBR as T3 on T1~RACCT = T3~GL_FROM and T3~GL_TO is initial
        fields distinct RBUKRS as BUKRS, BELNR, GJAHR, BUZEI, POPER as H_MONAT, T1~RFAREA as FKBER, RACCT as HKONT, HSL as DMBTR, DRCRK as SHKZG,
                          RCNTR as KOSTL, PRCTR, DOCLN,
        case when T2~ABBR is not null then T2~ABBR
             when T3~ABBR is not initial then T3~ABBR
        else ' '
        end as ABBR
        where RBUKRS = @P_BUKRS
        and   GJAHR = @P_CGJAHR
        and   RACCT in @R_GL_BSEG
        and   T2~FKBER = '1400'
        and   T1~RFAREA = '1400'
        AND   t2~RPT_TYPE = @l_rpt_type
        appending table @LT_BSEG_CP_C.

      select from ACDOCA as T1 left outer join ZFI_RPT_GL_ABBR as T2 on T1~RACCT >= T2~GL_FROM and T1~RACCT <= T2~GL_TO and T2~GL_TO is not null
                       left outer join ZFI_RPT_GL_ABBR as T3 on T1~RACCT = T3~GL_FROM and T3~GL_TO is initial
        fields distinct RBUKRS as BUKRS, BELNR, GJAHR, BUZEI, POPER as H_MONAT, T1~RFAREA as FKBER, RACCT as HKONT, HSL as DMBTR, DRCRK as SHKZG,
                          RCNTR as KOSTL, PRCTR, DOCLN,
        case when T2~ABBR is not null then T2~ABBR
             when T3~ABBR is not initial then T3~ABBR
        else ' '
        end as ABBR
        where RBUKRS = @P_BUKRS
        and   GJAHR = @P_CGJAHR
        and   RACCT in @R_GL_BSEG
        and   T2~FKBER = '1300'
        and   T1~RFAREA = '1300'
        AND   t2~RPT_TYPE = @l_rpt_type
        appending table @LT_BSEG_CP_C.

    endif.

    if LT_BSEG_CP_C[] is not initial.
      append lines of LT_BSEG_CP_C to LT_TEMP_BS_CP.
      append lines of LT_BSEG_CP_C to LT_TEMP_BS_CC.
      append lines of LT_BSEG_CP_C to LT_TEMP_BS_PC.
    endif.
**------------- Distinct Data for cost center & profit center -------------**
    sort LT_TEMP_BS_CP by HKONT ABBR KOSTL PRCTR.
    sort LT_TEMP_BS_CC by HKONT ABBR KOSTL.
    sort LT_TEMP_BS_PC by HKONT ABBR PRCTR.

    delete adjacent duplicates from LT_TEMP_BS_CP comparing HKONT ABBR KOSTL PRCTR.
    delete adjacent duplicates from LT_TEMP_BS_CC comparing HKONT ABBR KOSTL.
    delete adjacent duplicates from LT_TEMP_BS_PC comparing HKONT ABBR PRCTR.

    if LT_TEMP_BS_CP is not initial.
      select * from CSKT for all entries in @LT_TEMP_BS_CP
        where KOSTL = @LT_TEMP_BS_CP-KOSTL
        and   SPRAS = 'E'
        into table @data(LT_CSKT).

      select * from CEPCT for all entries in @LT_TEMP_BS_CP
        where PRCTR = @LT_TEMP_BS_CP-PRCTR
        and   SPRAS = 'E'
        into table @data(LT_CEPCT).
    endif.

    "-- GL data
    loop at LT_TEMP_GLT0 into data(LS_GLT0).

      append value #( ABBR = LS_GLT0-ABBR
                      ABBR_TEXT = LT_ABBR[ ABBR = LS_GLT0-ABBR ]-ABBR_TEXT
                      GL = LS_GLT0-RACCT
                      GL_TEXT = LT_SKAT[ SAKNR = LS_GLT0-RACCT ]-TXT50
                      JAN = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLT in LT_GLT0 where ( RACCT = LS_GLT0-RACCT ) next X = X + GLT-HSL01 )
                      FEB = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLT in LT_GLT0 where ( RACCT = LS_GLT0-RACCT ) next X = X + GLT-HSL02 )
                      MAR = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLT in LT_GLT0 where ( RACCT = LS_GLT0-RACCT ) next X = X + GLT-HSL03 )
                      APR = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLT in LT_GLT0 where ( RACCT = LS_GLT0-RACCT ) next X = X + GLT-HSL04 )
                      MAY = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLT in LT_GLT0 where ( RACCT = LS_GLT0-RACCT ) next X = X + GLT-HSL05 )
                      JUN = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLT in LT_GLT0 where ( RACCT = LS_GLT0-RACCT ) next X = X + GLT-HSL06 )
                      JUL = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLT in LT_GLT0 where ( RACCT = LS_GLT0-RACCT ) next X = X + GLT-HSL07 )
                      AUG = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLT in LT_GLT0 where ( RACCT = LS_GLT0-RACCT ) next X = X + GLT-HSL08 )
                      SEP = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLT in LT_GLT0 where ( RACCT = LS_GLT0-RACCT ) next X = X + GLT-HSL09 )
                      OCT = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLT in LT_GLT0 where ( RACCT = LS_GLT0-RACCT ) next X = X + GLT-HSL10 )
                      NOV = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLT in LT_GLT0 where ( RACCT = LS_GLT0-RACCT ) next X = X + GLT-HSL11 )
                      DEC = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLT in LT_GLT0 where ( RACCT = LS_GLT0-RACCT ) next X = X + GLT-HSL12 )
                      bal_carry_fwd = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLT in LT_GLT0 where ( RACCT = LS_GLT0-RACCT ) next X = X + GLT-HSLvt )

                      ""-- compairson period
                      JANC = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLTC in LT_GLT0_C where ( RACCT = LS_GLT0-RACCT ) next X = X + GLTC-HSL01 )
                      FEBC = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLTC in LT_GLT0_C where ( RACCT = LS_GLT0-RACCT ) next X = X + GLTC-HSL02 )
                      MARC = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLTC in LT_GLT0_C where ( RACCT = LS_GLT0-RACCT ) next X = X + GLTC-HSL03 )
                      APRC = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLTC in LT_GLT0_C where ( RACCT = LS_GLT0-RACCT ) next X = X + GLTC-HSL04 )
                      MAYC = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLTC in LT_GLT0_C where ( RACCT = LS_GLT0-RACCT ) next X = X + GLTC-HSL05 )
                      JUNC = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLTC in LT_GLT0_C where ( RACCT = LS_GLT0-RACCT ) next X = X + GLTC-HSL06 )
                      JULC = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLTC in LT_GLT0_C where ( RACCT = LS_GLT0-RACCT ) next X = X + GLTC-HSL07 )
                      AUGC = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLTC in LT_GLT0_C where ( RACCT = LS_GLT0-RACCT ) next X = X + GLTC-HSL08 )
                      SEPC = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLTC in LT_GLT0_C where ( RACCT = LS_GLT0-RACCT ) next X = X + GLTC-HSL09 )
                      OCTC = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLTC in LT_GLT0_C where ( RACCT = LS_GLT0-RACCT ) next X = X + GLTC-HSL10 )
                      NOVC = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLTC in LT_GLT0_C where ( RACCT = LS_GLT0-RACCT ) next X = X + GLTC-HSL11 )
                      DECC = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLTC in LT_GLT0_C where ( RACCT = LS_GLT0-RACCT ) next X = X + GLTC-HSL12 )
                      bal_carry_fwd_c = reduce FINS_VHCUR12( init X type FINS_VHCUR12 for  GLTC in LT_GLT0_C where ( RACCT = LS_GLT0-RACCT ) next X = X + GLTC-HSLvt )

                                                 ) to IT_FINAL_I.
    endloop.

    loop at LT_TEMP_BSEG into data(LS_BSEG).

      append value ST_FINAL( ABBR = LS_BSEG-ABBR
                             ABBR_TEXT = LT_ABBR[ ABBR = LS_BSEG-ABBR ]-ABBR_TEXT
                             GL = LS_BSEG-HKONT
                             GL_TEXT = LT_SKAT[ SAKNR = LS_BSEG-HKONT ]-TXT50
                             FKBER = LS_BSEG-FKBER
                             JAN = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS in LT_BSEG where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '1' )
*                                                                NEXT x = COND #( WHEN bs-shkzg EQ 'S' THEN x + bs-dmbtr
*                                                                                 WHEN bs-shkzg EQ 'H' THEN x - bs-dmbtr ) )
                                                                next X = X + BS-DMBTR )

                             FEB = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS in LT_BSEG where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '2' )
*                                                                NEXT x = COND #( WHEN bs-shkzg EQ 'S' THEN x + bs-dmbtr
*                                                                                 WHEN bs-shkzg EQ 'H' THEN x - bs-dmbtr ) )
                                                                next X = X + BS-DMBTR )

                             MAR = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS in LT_BSEG where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '3' )
*                                                                NEXT x = COND #( WHEN bs-shkzg EQ 'S' THEN x + bs-dmbtr
*                                                                                 WHEN bs-shkzg EQ 'H' THEN x - bs-dmbtr ) )
                                                                next X = X + BS-DMBTR )

                             APR = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS in LT_BSEG where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '4' )
*                                                                NEXT x = COND #( WHEN bs-shkzg EQ 'S' THEN x + bs-dmbtr
*                                                                                 WHEN bs-shkzg EQ 'H' THEN x - bs-dmbtr ) )
                                                                next X = X + BS-DMBTR )

                             MAY = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS in LT_BSEG where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '5' )
*                                                                NEXT x = COND #( WHEN bs-shkzg EQ 'S' THEN x + bs-dmbtr
*                                                                                 WHEN bs-shkzg EQ 'H' THEN x - bs-dmbtr ) )
                                                                next X = X + BS-DMBTR )

                             JUN = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS in LT_BSEG where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '6' )
*                                                                NEXT x = COND #( WHEN bs-shkzg EQ 'S' THEN x + bs-dmbtr
*                                                                                 WHEN bs-shkzg EQ 'H' THEN x - bs-dmbtr ) )
                                                                next X = X + BS-DMBTR )

                             JUL = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS in LT_BSEG where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '7' )
*                                                                NEXT x = COND #( WHEN bs-shkzg EQ 'S' THEN x + bs-dmbtr
*                                                                                 WHEN bs-shkzg EQ 'H' THEN x - bs-dmbtr ) )
                                                                next X = X + BS-DMBTR )

                             AUG = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS in LT_BSEG where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '8' )
*                                                                NEXT x = COND #( WHEN bs-shkzg EQ 'S' THEN x + bs-dmbtr
*                                                                                 WHEN bs-shkzg EQ 'H' THEN x - bs-dmbtr ) )
                                                                next X = X + BS-DMBTR )

                             SEP = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS in LT_BSEG where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '9' )
*                                                                NEXT x = COND #( WHEN bs-shkzg EQ 'S' THEN x + bs-dmbtr
*                                                                                 WHEN bs-shkzg EQ 'H' THEN x - bs-dmbtr ) )
                                                                next X = X + BS-DMBTR )

                             OCT = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS in LT_BSEG where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '10' )
*                                                                NEXT x = COND #( WHEN bs-shkzg EQ 'S' THEN x + bs-dmbtr
*                                                                                 WHEN bs-shkzg EQ 'H' THEN x - bs-dmbtr ) )
                                                                next X = X + BS-DMBTR )

                             NOV = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS in LT_BSEG where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '11' )
*                                                                NEXT x = COND #( WHEN bs-shkzg EQ 'S' THEN x + bs-dmbtr
*                                                                                 WHEN bs-shkzg EQ 'H' THEN x - bs-dmbtr ) )
                                                                next X = X + BS-DMBTR )

                             DEC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS in LT_BSEG where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '12' )
*                                                                NEXT x = COND #( WHEN bs-shkzg EQ 'S' THEN x + bs-dmbtr
*                                                                                 WHEN bs-shkzg EQ 'H' THEN x - bs-dmbtr ) )
                                                                next X = X + BS-DMBTR )

                             bal_carry_fwd = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS in LT_BSEG
                                                                  where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT IS INITIAL )
                                                                  next X = X + BS-DMBTR )

                             ""-- comparison period
                             JANC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BSC in LT_BSEG_C where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '1' )
*                                                                NEXT x = COND #( WHEN bsc-shkzg EQ 'S' THEN x + bsc-dmbtr
*                                                                                 WHEN bsc-shkzg EQ 'H' THEN x - bsc-dmbtr ) )
                                                                next X = X + BSC-DMBTR )

                             FEBC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BSC in LT_BSEG_C where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '2' )
*                                                                NEXT x = COND #( WHEN bsc-shkzg EQ 'S' THEN x + bsc-dmbtr
*                                                                                 WHEN bsc-shkzg EQ 'H' THEN x - bsc-dmbtr ) )
                                                                next X = X + BSC-DMBTR )

                             MARC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BSC in LT_BSEG_C where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '3' )
*                                                                NEXT x = COND #( WHEN bsc-shkzg EQ 'S' THEN x + bsc-dmbtr
*                                                                                 WHEN bsc-shkzg EQ 'H' THEN x - bsc-dmbtr ) )
                                                                next X = X + BSC-DMBTR )

                             APRC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BSC in LT_BSEG_C where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '4' )
*                                                                NEXT x = COND #( WHEN bsc-shkzg EQ 'S' THEN x + bsc-dmbtr
*                                                                                 WHEN bsc-shkzg EQ 'H' THEN x - bsc-dmbtr ) )
                                                                next X = X + BSC-DMBTR )

                             MAYC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BSC in LT_BSEG_C where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '5' )
*                                                                NEXT x = COND #( WHEN bsc-shkzg EQ 'S' THEN x + bsc-dmbtr
*                                                                                 WHEN bsc-shkzg EQ 'H' THEN x - bsc-dmbtr ) )
                                                                next X = X + BSC-DMBTR )

                             JUNC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BSC in LT_BSEG_C where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '6' )
*                                                                NEXT x = COND #( WHEN bsc-shkzg EQ 'S' THEN x + bsc-dmbtr
*                                                                                 WHEN bsc-shkzg EQ 'H' THEN x - bsc-dmbtr ) )
                                                                next X = X + BSC-DMBTR )

                             JULC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BSC in LT_BSEG_C where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '7' )
*                                                                NEXT x = COND #( WHEN bsc-shkzg EQ 'S' THEN x + bsc-dmbtr
*                                                                                 WHEN bsc-shkzg EQ 'H' THEN x - bsc-dmbtr ) )
                                                                next X = X + BSC-DMBTR )

                             AUGC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BSC in LT_BSEG_C where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '8' )
*                                                                NEXT x = COND #( WHEN bsc-shkzg EQ 'S' THEN x + bsc-dmbtr
*                                                                                 WHEN bsc-shkzg EQ 'H' THEN x - bsc-dmbtr ) )
                                                                next X = X + BSC-DMBTR )

                             SEPC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BSC in LT_BSEG_C where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '9' )
*                                                                NEXT x = COND #( WHEN bsc-shkzg EQ 'S' THEN x + bsc-dmbtr
*                                                                                 WHEN bsc-shkzg EQ 'H' THEN x - bsc-dmbtr ) )
                                                                next X = X + BSC-DMBTR )

                             OCTC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BSC in LT_BSEG_C where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '10' )
*                                                                NEXT x = COND #( WHEN bsc-shkzg EQ 'S' THEN x + bsc-dmbtr
*                                                                                 WHEN bsc-shkzg EQ 'H' THEN x - bsc-dmbtr ) )
                                                                next X = X + BSC-DMBTR )

                             NOVC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BSC in LT_BSEG_C where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '11' )
*                                                                NEXT x = COND #( WHEN bsc-shkzg EQ 'S' THEN x + bsc-dmbtr
*                                                                                 WHEN bsc-shkzg EQ 'H' THEN x - bsc-dmbtr ) )
                                                                next X = X + BSC-DMBTR )

                             DECC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BSC in LT_BSEG_C where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT = '12' )
*                                                                NEXT x = COND #( WHEN bsc-shkzg EQ 'S' THEN x + bsc-dmbtr
*                                                                                 WHEN bsc-shkzg EQ 'H' THEN x - bsc-dmbtr ) )
                                                                next X = X + BSC-DMBTR )

                             bal_carry_fwd_c = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BSC in LT_BSEG_C
                                                         where ( HKONT = LS_BSEG-HKONT and FKBER = LS_BSEG-FKBER and H_MONAT IS INITIAL )
                                                         next X = X + BSC-DMBTR )

                             ) to IT_FINAL_I.
    endloop.

    ""--- for GL -> cost center -> profit center
    perform BUILD_GL_COST_PROFIT_CENTER tables LT_TEMP_BS_CP
                                               LT_BSEG_CP
                                               LT_BSEG_CP_C
                                               LT_ABBR
                                               LT_SKAT
                                               LT_CSKT
                                               LT_CEPCT.

    ""--- for GL -> cost center
    perform BUILD_GL_COST_CENTER tables LT_TEMP_BS_CC
                                        LT_BSEG_CP
                                        LT_BSEG_CP_C
                                        LT_ABBR
                                        LT_SKAT
                                        LT_CSKT.

    ""-- For GL -> Profit Center
    perform BUILD_GL_PROFIT_CENTER tables LT_TEMP_BS_PC
                                          LT_BSEG_CP
                                          LT_BSEG_CP_C
                                          LT_ABBR
                                          LT_SKAT
                                          LT_CEPCT.

    ""-- for balance sheet add pervious month balance to current
    if r_bal = 'X'.
      perform BUILD_BAL_PERIOD_SUM.
    endif.

    ""-- clear value based on preiod selection
    loop at IT_FINAL_I assigning field-symbol(<FS_I>).

      if not '001' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_I>-JAN. endif.
      if not '002' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_I>-FEB. endif.
      if not '003' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_I>-MAR. endif.
      if not '004' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_I>-APR. endif.
      if not '005' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_I>-MAY. endif.
      if not '006' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_I>-JUN. endif.
      if not '007' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_I>-JUL. endif.
      if not '008' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_I>-AUG. endif.
      if not '009' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_I>-SEP. endif.
      if not '010' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_I>-OCT. endif.
      if not '011' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_I>-NOV. endif.
      if not '012' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_I>-DEC. endif.

      if not '001' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_I>-JANC. endif.
      if not '002' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_I>-FEBC. endif.
      if not '003' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_I>-MARC. endif.
      if not '004' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_I>-APRC. endif.
      if not '005' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_I>-MAYC. endif.
      if not '006' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_I>-JUNC. endif.
      if not '007' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_I>-JULC. endif.
      if not '008' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_I>-AUGC. endif.
      if not '009' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_I>-SEPC. endif.
      if not '010' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_I>-OCTC. endif.
      if not '011' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_I>-NOVC. endif.
      if not '012' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_I>-DECC. endif.

      <FS_I>-ACTUALS_YTD = <FS_I>-JAN +
                           <FS_I>-FEB +
                           <FS_I>-MAR +
                           <FS_I>-APR +
                           <FS_I>-MAY +
                           <FS_I>-JUN +
                           <FS_I>-JUL +
                           <FS_I>-AUG +
                           <FS_I>-SEP +
                           <FS_I>-OCT +
                           <FS_I>-NOV +
                           <FS_I>-DEC .

      <FS_I>-ACTUALS_YTDC = <FS_I>-JANC +
                           <FS_I>-FEBC +
                           <FS_I>-MARC +
                           <FS_I>-APRC +
                           <FS_I>-MAYC +
                           <FS_I>-JUNC +
                           <FS_I>-JULC +
                           <FS_I>-AUGC +
                           <FS_I>-SEPC +
                           <FS_I>-OCTC +
                           <FS_I>-NOVC +
                           <FS_I>-DECC .

    endloop.

    delete IT_FINAL_I where ACTUALS_YTD eq '0.00' and ACTUALS_YTDC eq '0.00'.

    case L_RPT_TYPE.
      when 'PNL' OR 'PNLST'.
*        PERFORM build_pnl TABLES lt_abbr.
        perform BUILD_PNL_DYNAMIC tables LT_ABBR LT_RPT_LAYO LT_ABBR_CALC.
      when 'BAL' OR 'BALST'.
*        PERFORM build_bal TABLES lt_abbr.
*        PERFORM build_bal_period_sum.
        perform BUILD_BAL_DYNAMIC tables LT_ABBR LT_RPT_LAYO LT_ABBR_CALC.
      when 'CFL'.
        perform BUILD_CFL_ITEM_OPEN_MIN_CLOSE tables LT_ABBR.
        perform BUILD_CFL_ITEM_CLOSE_MIN_OPEN tables LT_ABBR.
        perform BUILD_CFL tables LT_ABBR.
    endcase.

    loop at IT_FINAL_H assigning field-symbol(<FS_H>).
      <FS_H>-ACTUALS_YTD = <FS_H>-JAN +
                           <FS_H>-FEB +
                           <FS_H>-MAR +
                           <FS_H>-APR +
                           <FS_H>-MAY +
                           <FS_H>-JUN +
                           <FS_H>-JUL +
                           <FS_H>-AUG +
                           <FS_H>-SEP +
                           <FS_H>-OCT +
                           <FS_H>-NOV +
                           <FS_H>-DEC .

      <FS_H>-ACTUALS_YTDC = <FS_H>-JANC +
                           <FS_H>-FEBC +
                           <FS_H>-MARC +
                           <FS_H>-APRC +
                           <FS_H>-MAYC +
                           <FS_H>-JUNC +
                           <FS_H>-JULC +
                           <FS_H>-AUGC +
                           <FS_H>-SEPC +
                           <FS_H>-OCTC +
                           <FS_H>-NOVC +
                           <FS_H>-DECC .

    endloop.

  endif.

endform.
*&---------------------------------------------------------------------*
*& Form disp_data
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
form DISP_DATA .

  try.
      call method CL_SALV_TREE=>FACTORY
*    EXPORTING
*      r_container =
*      hide_header =
        importing
          R_SALV_TREE = GR_TREE
        changing
          T_TABLE     = IT_FINAL.
    catch CX_SALV_NO_NEW_DATA_ALLOWED CX_SALV_ERROR.
  endtry.

  perform TREE_SETTING changing GR_TREE.

  perform COLUMN_SETTING changing GR_TREE.

  perform CREATE_TREE.

  GR_TREE->SET_SCREEN_STATUS(
    PFSTATUS = 'SALV_STANDARD'
    REPORT   = SY-REPID
    SET_FUNCTIONS =  GR_TREE->C_FUNCTIONS_ALL ).

  perform SET_LAYOUT changing GR_TREE.

  perform REGISTER_EVENTS changing GR_TREE.

  GR_TREE->DISPLAY( ).


endform.
*&---------------------------------------------------------------------*
*& Form build_header_table
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LT_ABBR
*&      --> P_
*&---------------------------------------------------------------------*
form BUILD_HEADER_TABLE  tables   P_LT_ABBR structure ZFI_RPT_GL_ABBR
                         using    P_ABBR.

  append value ST_FINAL( ABBR = P_ABBR
                         ABBR_TEXT = P_LT_ABBR[ ABBR = P_ABBR ]-ABBR_TEXT
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-JAN )
                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-FEB )
                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-MAR )
                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-APR )
                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-MAY )
                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-JUN )
                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-JUL )
                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-AUG )
                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-SEP )
                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-OCT )
                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-NOV )
                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-DEC )

                         JANC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-JANC )
                         FEBC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-FEBC )
                         MARC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-MARC )
                         APRC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-APRC )
                         MAYC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-MAYC )
                         JUNC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-JUNC )
                         JULC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-JULC )
                         AUGC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-AUGC )
                         SEPC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-SEPC )
                         OCTC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-OCTC )
                         NOVC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-NOVC )
                         DECC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-DECC )
                       ) to IT_FINAL_H.

endform.
*&---------------------------------------------------------------------*
*& Form add_header
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LS_H
*&      --> P_
*&      <-- L_ABBR_HEAD
*&---------------------------------------------------------------------*
form ADD_HEADER  using    P_LS type ST_FINAL
                          P_KEY
                 changing P_L_ABBR_HEAD.

  data(L_NODES) = GR_TREE->GET_NODES( ).

  try.

*      data: LT_TREE_NODE type CL_SALV_NODES=>YT_ITEM_LAYOUT.

*    lt_tree_node = VALUE #( ( style = 'C310' ) ).

      data(L_NODE) = L_NODES->ADD_NODE( RELATED_NODE = P_KEY
                                          RELATIONSHIP = CL_GUI_COLUMN_TREE=>RELAT_LAST_CHILD

                                          ROW_STYLE      = switch #( P_LS-ABBR when 'NR' or 'TCOS' or 'GPL' or 'OPL' or 'NPLBT' or 'NPLAT'
                                                                      then IF_SALV_C_TREE_STYLE=>EMPHASIZED )
*                                        it_item_layout = SWITCH #( p_ls-abbr WHEN 'NR' OR 'TCOS' OR 'GPL' OR 'OPL' OR 'NPLBT' OR 'NPLAT'
*                                                                    THEN lt_tree_node )
                                                                       ).

      data(L_TEXT) = P_LS-ABBR.
      L_NODE->SET_TEXT( conv LVC_VALUE( L_TEXT ) ).

      data: LS_FINAL type ST_FINAL.
      LS_FINAL = P_LS.
*      LS_FINAL-ABBR = '1'.

      L_NODE->SET_DATA_ROW( LS_FINAL ).

      P_L_ABBR_HEAD = L_NODE->GET_KEY( ).

    catch CX_SALV_MSG.

  endtry.

endform.
*&---------------------------------------------------------------------*
*& Form add_item
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LS_I
*&      --> L_ABBR_HEAD
*&      <-- L_ABBR_ITEM
*&---------------------------------------------------------------------*
form ADD_ITEM  using    P_LS type ST_FINAL
                        P_L_ABBR_HEAD
               changing P_L_ABBR_ITEM.

  data(L_NODES) = GR_TREE->GET_NODES( ).

  try.

      data(L_NODE) = L_NODES->ADD_NODE( RELATED_NODE = P_L_ABBR_HEAD
                                          RELATIONSHIP = CL_GUI_COLUMN_TREE=>RELAT_LAST_CHILD ).


      data(L_TEXT) = 'GL' && '-' && | | && P_LS-GL.
      L_NODE->SET_TEXT( conv LVC_VALUE( L_TEXT ) ).

      data: LS_FINAL type ST_FINAL.
      LS_FINAL = P_LS.
*      LS_FINAL-ABBR = '2'.

      L_NODE->SET_DATA_ROW( LS_FINAL ).

      P_L_ABBR_ITEM = L_NODE->GET_KEY( ).

    catch CX_SALV_MSG.

  endtry.

endform.
*&---------------------------------------------------------------------*
*& Form column_setting
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      <-- GR_TREE
*&---------------------------------------------------------------------*
form COLUMN_SETTING  changing P_GR_TREE type ref to CL_SALV_TREE.

  data(LR_COLUMNS) = P_GR_TREE->GET_COLUMNS( ).
*  lr_columns->set_optimize( ).

  data(L_VIS) = ABAP_TRUE.
  data(L_VIS2) = ABAP_TRUE.
  data(L_VIS3) = ABAP_TRUE.
  data(L_VIS4) = ABAP_TRUE.

  if R_DET eq 'X' and R_BAL eq 'X'.
    L_VIS2 = ABAP_FALSE.
  elseif R_CON eq 'X'.
    L_VIS = ABAP_FALSE.
    L_VIS2 = ABAP_FALSE.
  endif.

  if R_BAL eq 'X'.
    L_VIS3 = ABAP_FALSE.
    L_VIS4 = ABAP_FALSE.
  elseif R_PNL eq 'X' and P_COMPAR eq 'X'.
    L_VIS3 = ABAP_TRUE.
    L_VIS4 = ABAP_TRUE.
  elseif R_PNL eq 'X' and P_COMPAR ne 'X'.
    L_VIS4 = ABAP_FALSE.
  endif.

*      IF p_compar EQ 'X'.
*        lv_visible = abap_true.
*      ELSE.
*        lv_visible = abap_false.
*      ENDIF.

  try.
      data(LR_COLUMN) = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( 'ABBR' ) ).
      LR_COLUMN->SET_VISIBLE( ABAP_FALSE ).

      LR_COLUMN = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( 'ABBR_TEXT' ) ).
      LR_COLUMN->SET_OUTPUT_LENGTH( 40 ).

      LR_COLUMN = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( 'GL' ) ).
      LR_COLUMN->SET_VISIBLE( ABAP_FALSE ).
      LR_COLUMN->SET_VISIBLE( L_VIS ).
*    lr_column->set_output_length( 20 ).

      LR_COLUMN = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( 'GL_TEXT' ) ).
      LR_COLUMN->SET_SHORT_TEXT( 'G/L Desc.' ).
      LR_COLUMN->SET_MEDIUM_TEXT( 'G/L Description' ).
      LR_COLUMN->SET_LONG_TEXT( 'G/L Description' ).
      LR_COLUMN->SET_OUTPUT_LENGTH( 50 ).
      LR_COLUMN->SET_VISIBLE( L_VIS ).

      LR_COLUMN = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( 'FKBER' ) ).
      LR_COLUMN->SET_OUTPUT_LENGTH( 15 ).
      LR_COLUMN->SET_VISIBLE( L_VIS2 ).

      LR_COLUMN = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( 'KOSTL' ) ).
      LR_COLUMN->SET_OUTPUT_LENGTH( 15 ).
      LR_COLUMN->SET_VISIBLE( L_VIS2 ).

      LR_COLUMN = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( 'KTEXT' ) ).
      LR_COLUMN->SET_SHORT_TEXT( 'CoCtr Desc' ).
      LR_COLUMN->SET_MEDIUM_TEXT( 'Cost Ctr. Descrip.' ).
      LR_COLUMN->SET_LONG_TEXT( 'Cost Center Description' ).
      LR_COLUMN->SET_OUTPUT_LENGTH( 50 ).
      LR_COLUMN->SET_VISIBLE( L_VIS2 ).

      LR_COLUMN = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( 'PRCTR' ) ).
      LR_COLUMN->SET_OUTPUT_LENGTH( 15 ).
      LR_COLUMN->SET_VISIBLE( L_VIS ).

      LR_COLUMN = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( 'LTEXT' ) ).
      LR_COLUMN->SET_SHORT_TEXT( 'PrCtr Desc' ).
      LR_COLUMN->SET_MEDIUM_TEXT( 'Profit Ctr. Descrip.' ).
      LR_COLUMN->SET_LONG_TEXT( 'Profit Center Description' ).
      LR_COLUMN->SET_OUTPUT_LENGTH( 50 ).
      LR_COLUMN->SET_VISIBLE( L_VIS ).

      loop at LT_MONTH_MAP assigning field-symbol(<FS_MAP>).

*        IF lv_current_period >= s_period-low AND lv_current_period <= s_period-high.
        if <FS_MAP>-PERIOD >= S_PERIOD-LOW and <FS_MAP>-PERIOD <= S_PERIOD-HIGH.
          data(LV_VISIBLE) = ABAP_TRUE. " Within range: Visible
        else.
          LV_VISIBLE = ABAP_FALSE. " Outside range: Hidden
        endif.

        try.
            LR_COLUMN = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( <FS_MAP>-FIELD ) ).
            LR_COLUMN->SET_VISIBLE( LV_VISIBLE ).

            LR_COLUMN->SET_SHORT_TEXT( <FS_MAP>-FIELD && '-' && P_GJAHR ).
            LR_COLUMN->SET_MEDIUM_TEXT( <FS_MAP>-FIELD && '-' && P_GJAHR ).
            LR_COLUMN->SET_LONG_TEXT( <FS_MAP>-FIELD && '-' && P_GJAHR ).
            LR_COLUMN->SET_OUTPUT_LENGTH( 20 ).

          catch CX_SALV_NOT_FOUND.

        endtry.

        ""-- for comparison period
        if <FS_MAP>-PERIOD >= S_CPER-LOW and <FS_MAP>-PERIOD <= S_CPER-HIGH and P_COMPAR eq 'X'.
          LV_VISIBLE = ABAP_TRUE. " Within range: Visible
        else.
          LV_VISIBLE = ABAP_FALSE. " Outside range: Hidden
        endif.

        try.
            LR_COLUMN = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( <FS_MAP>-FIELDC ) ).
            LR_COLUMN->SET_VISIBLE( LV_VISIBLE ).

            LR_COLUMN->SET_SHORT_TEXT( <FS_MAP>-FIELD && '-' && P_CGJAHR ).
            LR_COLUMN->SET_MEDIUM_TEXT( <FS_MAP>-FIELD && '-' && P_CGJAHR ).
            LR_COLUMN->SET_LONG_TEXT( <FS_MAP>-FIELD && '-' && P_CGJAHR ).
            LR_COLUMN->SET_OUTPUT_LENGTH( 20 ).

          catch CX_SALV_NOT_FOUND.

        endtry.


      endloop.

      LR_COLUMN = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( 'ACTUALS_YTD' ) ).
      LR_COLUMN->SET_SHORT_TEXT( 'Total' && '-' && P_GJAHR ).
      LR_COLUMN->SET_MEDIUM_TEXT( 'Total'  && '-' && P_GJAHR ).
      LR_COLUMN->SET_LONG_TEXT( 'Total'  && '-' && P_GJAHR ).
      LR_COLUMN->SET_OUTPUT_LENGTH( 40 ).
      LR_COLUMN->SET_VISIBLE( L_VIS3 ).

      LR_COLUMN = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( 'HEADER_SUBTOTAL' ) ).
      LR_COLUMN->SET_VISIBLE( ABAP_FALSE ).

      LR_COLUMN = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( 'ACTUALS_YTDC' ) ).
      LR_COLUMN->SET_SHORT_TEXT( 'Total' && '-' && P_CGJAHR ).
      LR_COLUMN->SET_MEDIUM_TEXT( 'Total' && '-' && P_CGJAHR ).
      LR_COLUMN->SET_LONG_TEXT( 'Total'  && '-' && P_CGJAHR ).
      LR_COLUMN->SET_OUTPUT_LENGTH( 40 ).
      LR_COLUMN->SET_VISIBLE( L_VIS4 ).

      LR_COLUMN = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( 'AMOUNT' ) ).
      LR_COLUMN->SET_VISIBLE( ABAP_FALSE ).

      LR_COLUMN = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( 'BAL_CARRY_FWD' ) ).
      LR_COLUMN->SET_VISIBLE( ABAP_FALSE ).

      LR_COLUMN = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( 'BAL_CARRY_FWD_C' ) ).
      LR_COLUMN->SET_VISIBLE( ABAP_FALSE ).

*      lr_column = CAST cl_salv_column_tree( lr_columns->get_column( 'JAN' ) ).
*      lr_column->set_short_text( 'JAN-' && p_gjahr ).
*      lr_column->set_medium_text( 'JAN-' && p_gjahr ).
*      lr_column->set_long_text( 'JAN-' && p_gjahr ).
*      lr_column->set_output_length( 20 ).
*
*      lr_column = CAST cl_salv_column_tree( lr_columns->get_column( 'FEB' ) ).
*      lr_column->set_short_text( 'FEB-' && p_gjahr ).
*      lr_column->set_medium_text( 'FEB-' && p_gjahr ).
*      lr_column->set_long_text( 'FEB-' && p_gjahr ).
*      lr_column->set_output_length( 20 ).
*
*      lr_column = CAST cl_salv_column_tree( lr_columns->get_column( 'MAR' ) ).
*      lr_column->set_short_text( 'MAR-' && p_gjahr ).
*      lr_column->set_medium_text( 'MAR-' && p_gjahr ).
*      lr_column->set_long_text( 'MAR-' && p_gjahr ).
*      lr_column->set_output_length( 20 ).
*
*      lr_column = CAST cl_salv_column_tree( lr_columns->get_column( 'APR' ) ).
*      lr_column->set_short_text( 'APR-' && p_gjahr ).
*      lr_column->set_medium_text( 'APR-' && p_gjahr ).
*      lr_column->set_long_text( 'APR-' && p_gjahr ).
*      lr_column->set_output_length( 20 ).
*
*      lr_column = CAST cl_salv_column_tree( lr_columns->get_column( 'MAY' ) ).
*      lr_column->set_short_text( 'MAY-' && p_gjahr ).
*      lr_column->set_medium_text( 'MAY-' && p_gjahr ).
*      lr_column->set_long_text( 'MAY-' && p_gjahr ).
*      lr_column->set_output_length( 20 ).
*
*      lr_column = CAST cl_salv_column_tree( lr_columns->get_column( 'JUN' ) ).
*      lr_column->set_short_text( 'JUN-' && p_gjahr ).
*      lr_column->set_medium_text( 'JUN-' && p_gjahr ).
*      lr_column->set_long_text( 'JUN-' && p_gjahr ).
*      lr_column->set_output_length( 20 ).
*
*      lr_column = CAST cl_salv_column_tree( lr_columns->get_column( 'JUL' ) ).
*      lr_column->set_short_text( 'JUL-' && p_gjahr ).
*      lr_column->set_medium_text( 'JUL-' && p_gjahr ).
*      lr_column->set_long_text( 'JUL-' && p_gjahr ).
*      lr_column->set_output_length( 20 ).
*
*      lr_column = CAST cl_salv_column_tree( lr_columns->get_column( 'AUG' ) ).
*      lr_column->set_short_text( 'AUG-' && p_gjahr ).
*      lr_column->set_medium_text( 'AUG-' && p_gjahr ).
*      lr_column->set_long_text( 'AUG-' && p_gjahr ).
*      lr_column->set_output_length( 20 ).
*
*      lr_column = CAST cl_salv_column_tree( lr_columns->get_column( 'SEP' ) ).
*      lr_column->set_short_text( 'SEP-' && p_gjahr ).
*      lr_column->set_medium_text( 'SEP-' && p_gjahr ).
*      lr_column->set_long_text( 'SEP-' && p_gjahr ).
*      lr_column->set_output_length( 20 ).
*
*      lr_column = CAST cl_salv_column_tree( lr_columns->get_column( 'OCT' ) ).
*      lr_column->set_short_text( 'OCT-' && p_gjahr ).
*      lr_column->set_medium_text( 'OCT-' && p_gjahr ).
*      lr_column->set_long_text( 'OCT-' && p_gjahr ).
*      lr_column->set_output_length( 20 ).
*
*      lr_column = CAST cl_salv_column_tree( lr_columns->get_column( 'NOV' ) ).
*      lr_column->set_short_text( 'NOV-' && p_gjahr ).
*      lr_column->set_medium_text( 'NOV-' && p_gjahr ).
*      lr_column->set_long_text( 'NOV-' && p_gjahr ).
*      lr_column->set_output_length( 20 ).
*
*      lr_column = CAST cl_salv_column_tree( lr_columns->get_column( 'DEC' ) ).
*      lr_column->set_short_text( 'DEC-' && p_gjahr ).
*      lr_column->set_medium_text( 'DEC-' && p_gjahr ).
*      lr_column->set_long_text( 'DEC-' && p_gjahr ).
*      lr_column->set_output_length( 20 ).

    catch CX_SALV_NOT_FOUND.

  endtry.

endform.
*&---------------------------------------------------------------------*
*& Form tree_setting
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      <-- GR_TREE
*&---------------------------------------------------------------------*
form TREE_SETTING  changing P_GR_TREE type ref to CL_SALV_TREE.

  data(LR_SETTINGS) = P_GR_TREE->GET_TREE_SETTINGS( ).
  LR_SETTINGS->SET_HEADER( cond #( when R_PNL eq 'X' then 'Profit & Loss'
                                   when R_BAL eq 'X' then 'Balance Sheet'
                                   when R_CFL eq 'X' then 'Cash Flow' ) ).

  LR_SETTINGS->SET_HIERARCHY_HEADER( 'Hierarchy' ).
  LR_SETTINGS->SET_HIERARCHY_TOOLTIP( 'This is the hierarchy column' ).
  LR_SETTINGS->SET_HIERARCHY_SIZE( 25 ).
  LR_SETTINGS->SET_HIERARCHY_ICON( '@3Q@' ).

endform.
*&---------------------------------------------------------------------*
*& Form create_tree
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
form CREATE_TREE .

  data: L_ABBR_HEAD type LVC_NKEY,
        L_ABBR_ITEM type LVC_NKEY,
        L_ABBR_CC   type LVC_NKEY,
        L_ABBR_CP   type LVC_NKEY,
        L_ABBR_PC   type LVC_NKEY.

  loop at IT_FINAL_H into data(LS_H).

    on change of LS_H-ABBR.
      perform ADD_HEADER using LS_H
                               ''
                         changing L_ABBR_HEAD.
    endon.

    if R_DET = 'X'.
      loop at IT_FINAL_I into data(LS_I) where ABBR = LS_H-ABBR.
        perform ADD_ITEM using LS_I
                               L_ABBR_HEAD
                               changing L_ABBR_ITEM.
        ""-- P & N
        if R_PNL = 'X'.
          on change of LS_I-GL.

            loop at IT_FINAL_CC into data(LS_CC) where GL = LS_I-GL and ABBR = LS_I-ABBR.

              perform ADD_CC_LINE using     LS_CC
                                            L_ABBR_ITEM
                                  changing  L_ABBR_CC.

              loop at IT_FINAL_CP into data(LS_CP) where GL = LS_I-GL and KOSTL = LS_CC-KOSTL and ABBR = LS_I-ABBR.
                perform ADD_CP_LINE using LS_CP
                                            L_ABBR_CC
                                  changing  L_ABBR_CP.
              endloop.

            endloop.

          endon.
        endif.

        ""-- balance sheet
        if R_BAL = 'X'.
          on change of LS_I-GL.
            loop at IT_FINAL_PC into data(LS_PC) where GL = LS_I-GL.
              perform ADD_PC_LINE using LS_PC
                                        L_ABBR_ITEM
                                  changing L_ABBR_PC.
            endloop.
          endon.
        endif.

      endloop.
    endif.


  endloop.

endform.
*&---------------------------------------------------------------------*
*& Form build_pnl
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
form BUILD_PNL tables LT_ABBR structure ZFI_RPT_GL_ABBR.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'GR'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'RD'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'OR'.

  append value ST_FINAL( ABBR = 'NR'
                         ABBR_TEXT = 'Net Revenue'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'GR' or ABBR =  'RD' or ABBR =  'OR' )
                                                    next X = cond #( when LF-ABBR eq 'RD' then X - LF-JAN
                                                                                       else X + LF-JAN ) )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = 'GR' or ABBR =  'RD' or ABBR =  'OR' )
                                                    next X = cond #( when LF-ABBR eq 'RD' then X - LF-FEB
                                                                                       else X + LF-FEB ) )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = 'GR' or ABBR =  'RD' or ABBR =  'OR' )
                                                    next X = cond #( when LF-ABBR eq 'RD' then X - LF-MAR
                                                                                       else X + LF-MAR ) )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = 'GR' or ABBR =  'RD' or ABBR =  'OR' )
                                                    next X = cond #( when LF-ABBR eq 'RD' then X - LF-APR
                                                                                       else X + LF-APR ) )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = 'GR' or ABBR =  'RD' or ABBR =  'OR' )
                                                    next X = cond #( when LF-ABBR eq 'RD' then X - LF-MAY
                                                                                       else X + LF-MAY ) )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = 'GR' or ABBR =  'RD' or ABBR =  'OR' )
                                                    next X = cond #( when LF-ABBR eq 'RD' then X - LF-JUN
                                                                                       else X + LF-JUN ) )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = 'GR' or ABBR =  'RD' or ABBR =  'OR' )
                                                    next X = cond #( when LF-ABBR eq 'RD' then X - LF-JUL
                                                                                       else X + LF-JUL ) )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = 'GR' or ABBR =  'RD' or ABBR =  'OR' )
                                                    next X = cond #( when LF-ABBR eq 'RD' then X - LF-AUG
                                                                                       else X + LF-AUG ) )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = 'GR' or ABBR =  'RD' or ABBR =  'OR' )
                                                    next X = cond #( when LF-ABBR eq 'RD' then X - LF-SEP
                                                                                       else X + LF-SEP ) )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = 'GR' or ABBR =  'RD' or ABBR =  'OR' )
                                                    next X = cond #( when LF-ABBR eq 'RD' then X - LF-OCT
                                                                                       else X + LF-OCT ) )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = 'GR' or ABBR =  'RD' or ABBR =  'OR' )
                                                    next X = cond #( when LF-ABBR eq 'RD' then X - LF-NOV
                                                                                       else X + LF-NOV ) )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = 'GR' or ABBR =  'RD' or ABBR =  'OR' )
                                                    next X = cond #( when LF-ABBR eq 'RD' then X - LF-DEC
                                                                                       else X + LF-DEC ) )

                       ) to IT_FINAL_H.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'MCC'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'MCO'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'DCC'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'NP'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'DME'.

  append value ST_FINAL( ABBR = 'TCOS'
                         ABBR_TEXT = 'Total Cost of Sales'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MCC' or ABBR =  'MCO' or ABBR =  'DCC' or
                                                                                                             ABBR = 'NP'  or ABBR =  'DME' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MCC' or ABBR =  'MCO' or ABBR =  'DCC' or
                                                                                                             ABBR = 'NP'  or ABBR =  'DME' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MCC' or ABBR =  'MCO' or ABBR =  'DCC' or
                                                                                                             ABBR = 'NP'  or ABBR =  'DME' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MCC' or ABBR =  'MCO' or ABBR =  'DCC' or
                                                                                                             ABBR = 'NP'  or ABBR =  'DME' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MCC' or ABBR =  'MCO' or ABBR =  'DCC' or
                                                                                                             ABBR = 'NP'  or ABBR =  'DME' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MCC' or ABBR =  'MCO' or ABBR =  'DCC' or
                                                                                                             ABBR = 'NP'  or ABBR =  'DME' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MCC' or ABBR =  'MCO' or ABBR =  'DCC' or
                                                                                                             ABBR = 'NP'  or ABBR =  'DME' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MCC' or ABBR =  'MCO' or ABBR =  'DCC' or
                                                                                                             ABBR = 'NP'  or ABBR =  'DME' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MCC' or ABBR =  'MCO' or ABBR =  'DCC' or
                                                                                                             ABBR = 'NP'  or ABBR =  'DME' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MCC' or ABBR =  'MCO' or ABBR =  'DCC' or
                                                                                                             ABBR = 'NP'  or ABBR =  'DME' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MCC' or ABBR =  'MCO' or ABBR =  'DCC' or
                                                                                                             ABBR = 'NP'  or ABBR =  'DME' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MCC' or ABBR =  'MCO' or ABBR =  'DCC' or
                                                                                                             ABBR = 'NP'  or ABBR =  'DME' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.

  append value ST_FINAL( ABBR = 'GPL'
                         ABBR_TEXT = 'Gross Profit/(Loss)'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'NR' or ABBR =  'TCOS' )
                                                    next X = cond #( when LF-ABBR eq 'NR' then X + LF-JAN
                                                                     else X - LF-JAN ) )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'NR' or ABBR =  'TCOS' )
                                                    next X = cond #( when LF-ABBR eq 'NR' then X + LF-FEB
                                                                     else X - LF-FEB ) )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'NR' or ABBR =  'TCOS' )
                                                    next X = cond #( when LF-ABBR eq 'NR' then X + LF-MAR
                                                                     else X - LF-MAR ) )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'NR' or ABBR =  'TCOS' )
                                                    next X = cond #( when LF-ABBR eq 'NR' then X + LF-APR
                                                                     else X - LF-APR ) )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'NR' or ABBR =  'TCOS' )
                                                    next X = cond #( when LF-ABBR eq 'NR' then X + LF-MAY
                                                                     else X - LF-MAY ) )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'NR' or ABBR =  'TCOS' )
                                                    next X = cond #( when LF-ABBR eq 'NR' then X + LF-JUN
                                                                     else X - LF-JUN ) )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'NR' or ABBR =  'TCOS' )
                                                    next X = cond #( when LF-ABBR eq 'NR' then X + LF-JUL
                                                                     else X - LF-JUL ) )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'NR' or ABBR =  'TCOS' )
                                                    next X = cond #( when LF-ABBR eq 'NR' then X + LF-AUG
                                                                     else X - LF-AUG ) )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'NR' or ABBR =  'TCOS' )
                                                    next X = cond #( when LF-ABBR eq 'NR' then X + LF-SEP
                                                                     else X - LF-SEP ) )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'NR' or ABBR =  'TCOS' )
                                                    next X = cond #( when LF-ABBR eq 'NR' then X + LF-OCT
                                                                     else X - LF-OCT ) )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'NR' or ABBR =  'TCOS' )
                                                    next X = cond #( when LF-ABBR eq 'NR' then X + LF-NOV
                                                                     else X - LF-NOV ) )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'NR' or ABBR =  'TCOS' )
                                                    next X = cond #( when LF-ABBR eq 'NR' then X + LF-DEC
                                                                     else X - LF-DEC ) )

                       ) to IT_FINAL_H.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'MAS'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'MAO'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'PC'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'TIC'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'AC'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'CC'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'MC'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'RENT'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'DFA'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'DLA'.

  append value ST_FINAL( ABBR = 'OE'
                         ABBR_TEXT = 'Operating Expense'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MAS' or ABBR =  'MAO'  or ABBR =  'PC' or
                                                                                                             ABBR = 'TIC' or ABBR =  'AC'   or ABBR =  'CC' or
                                                                                                             ABBR = 'MC'  or ABBR =  'RENT' or ABBR =  'DFA' or
                                                                                                             ABBR =  'DLA' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MAS' or ABBR =  'MAO'  or ABBR =  'PC' or
                                                                                                             ABBR = 'TIC' or ABBR =  'AC'   or ABBR =  'CC' or
                                                                                                             ABBR = 'MC'  or ABBR =  'RENT' or ABBR =  'DFA' or
                                                                                                             ABBR =  'DLA' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MAS' or ABBR =  'MAO'  or ABBR =  'PC' or
                                                                                                             ABBR = 'TIC' or ABBR =  'AC'   or ABBR =  'CC' or
                                                                                                             ABBR = 'MC'  or ABBR =  'RENT' or ABBR =  'DFA' or
                                                                                                             ABBR =  'DLA' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MAS' or ABBR =  'MAO'  or ABBR =  'PC' or
                                                                                                             ABBR = 'TIC' or ABBR =  'AC'   or ABBR =  'CC' or
                                                                                                             ABBR = 'MC'  or ABBR =  'RENT' or ABBR =  'DFA' or
                                                                                                             ABBR =  'DLA' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MAS' or ABBR =  'MAO'  or ABBR =  'PC' or
                                                                                                             ABBR = 'TIC' or ABBR =  'AC'   or ABBR =  'CC' or
                                                                                                             ABBR = 'MC'  or ABBR =  'RENT' or ABBR =  'DFA' or
                                                                                                             ABBR =  'DLA' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MAS' or ABBR =  'MAO'  or ABBR =  'PC' or
                                                                                                             ABBR = 'TIC' or ABBR =  'AC'   or ABBR =  'CC' or
                                                                                                             ABBR = 'MC'  or ABBR =  'RENT' or ABBR =  'DFA' or
                                                                                                             ABBR =  'DLA' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MAS' or ABBR =  'MAO'  or ABBR =  'PC' or
                                                                                                             ABBR = 'TIC' or ABBR =  'AC'   or ABBR =  'CC' or
                                                                                                             ABBR = 'MC'  or ABBR =  'RENT' or ABBR =  'DFA' or
                                                                                                             ABBR =  'DLA' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MAS' or ABBR =  'MAO'  or ABBR =  'PC' or
                                                                                                             ABBR = 'TIC' or ABBR =  'AC'   or ABBR =  'CC' or
                                                                                                             ABBR = 'MC'  or ABBR =  'RENT' or ABBR =  'DFA' or
                                                                                                             ABBR =  'DLA' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MAS' or ABBR =  'MAO'  or ABBR =  'PC' or
                                                                                                             ABBR = 'TIC' or ABBR =  'AC'   or ABBR =  'CC' or
                                                                                                             ABBR = 'MC'  or ABBR =  'RENT' or ABBR =  'DFA' or
                                                                                                             ABBR =  'DLA' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MAS' or ABBR =  'MAO'  or ABBR =  'PC' or
                                                                                                             ABBR = 'TIC' or ABBR =  'AC'   or ABBR =  'CC' or
                                                                                                             ABBR = 'MC'  or ABBR =  'RENT' or ABBR =  'DFA' or
                                                                                                             ABBR =  'DLA' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MAS' or ABBR =  'MAO'  or ABBR =  'PC' or
                                                                                                             ABBR = 'TIC' or ABBR =  'AC'   or ABBR =  'CC' or
                                                                                                             ABBR = 'MC'  or ABBR =  'RENT' or ABBR =  'DFA' or
                                                                                                             ABBR =  'DLA' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MAS' or ABBR =  'MAO'  or ABBR =  'PC' or
                                                                                                             ABBR = 'TIC' or ABBR =  'AC'   or ABBR =  'CC' or
                                                                                                             ABBR = 'MC'  or ABBR =  'RENT' or ABBR =  'DFA' or
                                                                                                             ABBR =  'DLA' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.

  append value ST_FINAL( ABBR = 'OPL'
                         ABBR_TEXT = 'Operating Profit/(Loss)'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'GPL' or ABBR =  'OE' )
                                                    next X = cond #( when LF-ABBR eq 'GPL' then X + LF-JAN
                                                                     else X - LF-JAN ) )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'GPL' or ABBR =  'OE' )
                                                    next X = cond #( when LF-ABBR eq 'GPL' then X + LF-FEB
                                                                     else X - LF-FEB ) )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'GPL' or ABBR =  'OE' )
                                                    next X = cond #( when LF-ABBR eq 'GPL' then X + LF-MAR
                                                                     else X - LF-MAR ) )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'GPL' or ABBR =  'OE' )
                                                    next X = cond #( when LF-ABBR eq 'GPL' then X + LF-APR
                                                                     else X - LF-APR ) )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'GPL' or ABBR =  'OE' )
                                                    next X = cond #( when LF-ABBR eq 'GPL' then X + LF-MAY
                                                                     else X - LF-MAY ) )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'GPL' or ABBR =  'OE' )
                                                    next X = cond #( when LF-ABBR eq 'GPL' then X + LF-JUN
                                                                     else X - LF-JUN ) )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'GPL' or ABBR =  'OE' )
                                                    next X = cond #( when LF-ABBR eq 'GPL' then X + LF-JUL
                                                                     else X - LF-JUL ) )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'GPL' or ABBR =  'OE' )
                                                    next X = cond #( when LF-ABBR eq 'GPL' then X + LF-AUG
                                                                     else X - LF-AUG ) )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'GPL' or ABBR =  'OE' )
                                                    next X = cond #( when LF-ABBR eq 'GPL' then X + LF-SEP
                                                                     else X - LF-SEP ) )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'GPL' or ABBR =  'OE' )
                                                    next X = cond #( when LF-ABBR eq 'GPL' then X + LF-OCT
                                                                     else X - LF-OCT ) )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'GPL' or ABBR =  'OE' )
                                                    next X = cond #( when LF-ABBR eq 'GPL' then X + LF-NOV
                                                                     else X - LF-NOV ) )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'GPL' or ABBR =  'OE' )
                                                    next X = cond #( when LF-ABBR eq 'GPL' then X + LF-DEC
                                                                     else X - LF-DEC ) )

                       ) to IT_FINAL_H.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'FI'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'ILA'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'FCE'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'ILA'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'IRA'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'GLFAD'.

  append value ST_FINAL( ABBR = 'NPLBT'
                         ABBR_TEXT = 'Net Profit/(Loss) Before Tax'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'MAS' or ABBR =  'MAO'  or ABBR =  'PC' or
                                                                                                             ABBR = 'TIC' or ABBR =  'AC'   or ABBR =  'CC' or
                                                                                                             ABBR = 'MC'  or ABBR =  'RENT' or ABBR =  'DFA' or
                                                                                                             ABBR =  'DLA' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'ZT'.

  append value ST_FINAL( ABBR = 'NPLAT'
                         ABBR_TEXT = 'Net Profit/(Loss) After Tax'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' or ABBR =  'ZT' )
                                                    next X = cond #( when LF-ABBR eq 'ZT' then X - LF-JAN
                                                                     else X + LF-JAN ) )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' or ABBR =  'ZT' )
                                                    next X = cond #( when LF-ABBR eq 'ZT' then X - LF-FEB
                                                                     else X + LF-FEB ) )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' or ABBR =  'ZT' )
                                                    next X = cond #( when LF-ABBR eq 'ZT' then X - LF-MAR
                                                                     else X + LF-MAR ) )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' or ABBR =  'ZT' )
                                                    next X = cond #( when LF-ABBR eq 'ZT' then X - LF-APR
                                                                     else X + LF-APR ) )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' or ABBR =  'ZT' )
                                                    next X = cond #( when LF-ABBR eq 'ZT' then X - LF-MAY
                                                                     else X + LF-MAY ) )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' or ABBR =  'ZT' )
                                                    next X = cond #( when LF-ABBR eq 'ZT' then X - LF-JUN
                                                                     else X + LF-JUN ) )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' or ABBR =  'ZT' )
                                                    next X = cond #( when LF-ABBR eq 'ZT' then X - LF-JUL
                                                                     else X + LF-JUL ) )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' or ABBR =  'ZT' )
                                                    next X = cond #( when LF-ABBR eq 'ZT' then X - LF-AUG
                                                                     else X + LF-AUG ) )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' or ABBR =  'ZT' )
                                                    next X = cond #( when LF-ABBR eq 'ZT' then X - LF-SEP
                                                                     else X + LF-SEP ) )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' or ABBR =  'ZT' )
                                                    next X = cond #( when LF-ABBR eq 'ZT' then X - LF-OCT
                                                                     else X + LF-OCT ) )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' or ABBR =  'ZT' )
                                                    next X = cond #( when LF-ABBR eq 'ZT' then X - LF-NOV
                                                                     else X + LF-NOV ) )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'OPL' or ABBR =  'FI'  or ABBR =  'ILA' or
                                                                                                             ABBR = 'FCE' or ABBR =  'ILA'   or ABBR =  'IRA' or
                                                                                                             ABBR = 'GLFAD' or ABBR =  'ZT' )
                                                    next X = cond #( when LF-ABBR eq 'ZT' then X - LF-DEC
                                                                     else X + LF-DEC ) )

                       ) to IT_FINAL_H.

endform.
*&---------------------------------------------------------------------*
*& Form build_bal
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LT_ABBR
*&---------------------------------------------------------------------*
form BUILD_BAL  tables   LT_ABBR structure ZFI_RPT_GL_ABBR.

  append value ST_FINAL( ABBR = 'AS'
                         ABBR_TEXT = 'Asset'
                       ) to IT_FINAL_H.

  append value ST_FINAL( ABBR = 'NCA'
                         ABBR_TEXT = 'Non Current Asset'
                       ) to IT_FINAL_H.

  append value ST_FINAL( ABBR = 'PPE'
                         ABBR_TEXT = 'Property Plant & Equipment'
                       ) to IT_FINAL_H.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'FEC'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'FEAD'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'FEI'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'FEAA'.

  append value ST_FINAL( ABBR = 'TPPE'
                         ABBR_TEXT = 'Total Property Plant & Equipment'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEC' or ABBR =  'FEAD'  or ABBR =  'FEI' or
                                                                                                             ABBR = 'FEAA' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEC' or ABBR =  'FEAD'  or ABBR =  'FEI' or
                                                                                                             ABBR = 'FEAA' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEC' or ABBR =  'FEAD'  or ABBR =  'FEI' or
                                                                                                             ABBR = 'FEAA' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEC' or ABBR =  'FEAD'  or ABBR =  'FEI' or
                                                                                                             ABBR = 'FEAA' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEC' or ABBR =  'FEAD'  or ABBR =  'FEI' or
                                                                                                             ABBR = 'FEAA' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEC' or ABBR =  'FEAD'  or ABBR =  'FEI' or
                                                                                                             ABBR = 'FEAA' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEC' or ABBR =  'FEAD'  or ABBR =  'FEI' or
                                                                                                             ABBR = 'FEAA' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEC' or ABBR =  'FEAD'  or ABBR =  'FEI' or
                                                                                                             ABBR = 'FEAA' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEC' or ABBR =  'FEAD'  or ABBR =  'FEI' or
                                                                                                             ABBR = 'FEAA' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEC' or ABBR =  'FEAD'  or ABBR =  'FEI' or
                                                                                                             ABBR = 'FEAA' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEC' or ABBR =  'FEAD'  or ABBR =  'FEI' or
                                                                                                             ABBR = 'FEAA' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEC' or ABBR =  'FEAD'  or ABBR =  'FEI' or
                                                                                                             ABBR = 'FEAA' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.

  append value ST_FINAL( ABBR = 'RUA'
                         ABBR_TEXT = 'Right of Use Assets'
                       ) to IT_FINAL_H.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'RABC'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'RBAD'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'RI'.

  append value ST_FINAL( ABBR = 'TRUA'
                         ABBR_TEXT = 'Total Right of Use Assets'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RABC' or ABBR =  'RBAD'  or ABBR =  'RI' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RABC' or ABBR =  'RBAD'  or ABBR =  'RI' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RABC' or ABBR =  'RBAD'  or ABBR =  'RI' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RABC' or ABBR =  'RBAD'  or ABBR =  'RI' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RABC' or ABBR =  'RBAD'  or ABBR =  'RI' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RABC' or ABBR =  'RBAD'  or ABBR =  'RI' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RABC' or ABBR =  'RBAD'  or ABBR =  'RI' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RABC' or ABBR =  'RBAD'  or ABBR =  'RI' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RABC' or ABBR =  'RBAD'  or ABBR =  'RI' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RABC' or ABBR =  'RBAD'  or ABBR =  'RI' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RABC' or ABBR =  'RBAD'  or ABBR =  'RI' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RABC' or ABBR =  'RBAD'  or ABBR =  'RI' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.

  append value ST_FINAL( ABBR = 'SI'
                         ABBR_TEXT = 'Software & Intangible'
                       ) to IT_FINAL_H.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'SIC'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'SIAA'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'SII'.

  append value ST_FINAL( ABBR = 'TSI'
                         ABBR_TEXT = 'Total Software and Intangible'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SIC' or ABBR =  'SIAA'  or ABBR =  'SII' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SIC' or ABBR =  'SIAA'  or ABBR =  'SII' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SIC' or ABBR =  'SIAA'  or ABBR =  'SII' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SIC' or ABBR =  'SIAA'  or ABBR =  'SII' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SIC' or ABBR =  'SIAA'  or ABBR =  'SII' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SIC' or ABBR =  'SIAA'  or ABBR =  'SII' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SIC' or ABBR =  'SIAA'  or ABBR =  'SII' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SIC' or ABBR =  'SIAA'  or ABBR =  'SII' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SIC' or ABBR =  'SIAA'  or ABBR =  'SII' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SIC' or ABBR =  'SIAA'  or ABBR =  'SII' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SIC' or ABBR =  'SIAA'  or ABBR =  'SII' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SIC' or ABBR =  'SIAA'  or ABBR =  'SII' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.

  append value ST_FINAL( ABBR = 'CWIP'
                         ABBR_TEXT = 'Capital Work In Progress'
                       ) to IT_FINAL_H.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'BUIL'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'PROJ'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'MOBAP'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'HISS'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'MELIN'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'MEMRI'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'WEBDE'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'FF'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'ITIH'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'OMELA'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'QUESY'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'SAPHS'.

  append value ST_FINAL( ABBR = 'TCWIP'
                         ABBR_TEXT = 'Total Capital Work In Progress'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'BUIL' or ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'BUIL' or ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'BUIL' or ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'BUIL' or ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'BUIL' or ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'BUIL' or ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'BUIL' or ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'BUIL' or ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'BUIL' or ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'BUIL' or ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'BUIL' or ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'BUIL' or ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'INVST'.

  append value ST_FINAL( ABBR = 'TINVS'
                         ABBR_TEXT = 'Total Investment'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'INVST' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'INVST' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'INVST' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'INVST' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'INVST' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'INVST' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'INVST' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'INVST' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'INVST' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'INVST' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'INVST' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'INVST' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'PPECA'.

  append value ST_FINAL( ABBR = 'TPPEC'
                         ABBR_TEXT = 'Total PPE Clearing Accounts'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPECA' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPECA' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPECA' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPECA' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPECA' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPECA' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPECA' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPECA' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPECA' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPECA' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPECA' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPECA' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.


  append value ST_FINAL( ABBR = 'TNCA'
                         ABBR_TEXT = 'Total Non Current Assets'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA'  )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA'  )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA'  )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA'  )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.

  append value ST_FINAL( ABBR = 'CA'
                         ABBR_TEXT = 'Current Asset'
                       ) to IT_FINAL_H.

  append value ST_FINAL( ABBR = 'CCE'
                         ABBR_TEXT = 'Cash and Cash Equivalents'
                       ) to IT_FINAL_H.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'CIH'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'BA'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'INVT'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'AR'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'DEPO'.

  append value ST_FINAL( ABBR = 'TCCE'
                         ABBR_TEXT = 'Total Cash and Cash Equivalents'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.

  append value ST_FINAL( ABBR = 'OCA'
                         ABBR_TEXT = 'Other Current Assets'
                       ) to IT_FINAL_H.

  append value ST_FINAL( ABBR = 'ANPP'
                         ABBR_TEXT = 'Adavances & Prepayments '
                       ) to IT_FINAL_H.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'EMPA'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'VATR'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'PREPE'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'OTHR'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'AFI'.

  append value ST_FINAL( ABBR = 'TANPP'
                         ABBR_TEXT = 'Total Advances & Prepayments'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'EMPA' or ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'EMPA' or ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'EMPA' or ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'EMPA' or ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'EMPA' or ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'EMPA' or ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'EMPA' or ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'EMPA' or ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'EMPA' or ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'EMPA' or ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'EMPA' or ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'EMPA' or ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.

  append value ST_FINAL( ABBR = 'TCA'
                         ABBR_TEXT = 'Total Currents Assets'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'CIH' or ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.


  append value ST_FINAL( ABBR = 'TA'
                         ABBR_TEXT = 'Total Assets'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA' or ABBR = 'CIH' or
                                                                                                             ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA' or ABBR = 'CIH' or
                                                                                                             ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA' or ABBR = 'CIH' or
                                                                                                             ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA' or ABBR = 'CIH' or
                                                                                                             ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA' or ABBR = 'CIH' or
                                                                                                             ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA' or ABBR = 'CIH' or
                                                                                                             ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA' or ABBR = 'CIH' or
                                                                                                             ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA' or ABBR = 'CIH' or
                                                                                                             ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA' or ABBR = 'CIH' or
                                                                                                             ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA' or ABBR = 'CIH' or
                                                                                                             ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA' or ABBR = 'CIH' or
                                                                                                             ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'FEAA' or ABBR =  'RBAD'  or ABBR =  'SIC' or
                                                                                                             ABBR = 'SIAA' or ABBR =  'SII'  or ABBR = 'BUIL' or
                                                                                                             ABBR =  'PROJ'  or ABBR =  'MOBAP' or
                                                                                                             ABBR = 'HISS' or ABBR =  'MELIN'  or ABBR =  'MEMRI' or
                                                                                                             ABBR = 'WEBDE' or ABBR =  'FF'  or ABBR =  'ITIH' or
                                                                                                             ABBR = 'OMELA' or ABBR =  'QUESY'  or ABBR =  'SAPHS' or
                                                                                                             ABBR = 'INVST' or ABBR = 'PPECA' or ABBR = 'CIH' or
                                                                                                             ABBR =  'BA'  or ABBR =  'INVT' or
                                                                                                             ABBR = 'AR' or ABBR =  'DEPO' or ABBR = 'EMPA' or
                                                                                                             ABBR =  'VATR'  or ABBR =  'PREPR' or
                                                                                                             ABBR = 'OTHR' or ABBR =  'AFI' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.

  append value ST_FINAL( ABBR = 'LB'
                         ABBR_TEXT = 'Liability'
                       ) to IT_FINAL_H.

  append value ST_FINAL( ABBR = 'CL'
                         ABBR_TEXT = 'Current Liabilities'
                       ) to IT_FINAL_H.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'ROULL'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'LTL'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'AP'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'ADRP'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'INTCD'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'SPA'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'VAT'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'EOSB'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'OTHA'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'STL'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'WHT'.

  append value ST_FINAL( ABBR = 'TCL'
                         ABBR_TEXT = 'Total Current Liabilities'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.

  append value ST_FINAL( ABBR = 'UCL'
                         ABBR_TEXT = 'Non Current Liabilities'
                       ) to IT_FINAL_H.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'ROULL'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'LTL'.

  append value ST_FINAL( ABBR = 'TUCL'
                         ABBR_TEXT = 'Total Non-Current Liabilities'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.

  append value ST_FINAL( ABBR = 'TL'
                         ABBR_TEXT = 'Total Liabilities'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT'  )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.

  append value ST_FINAL( ABBR = 'EQ'
                          ABBR_TEXT = 'Equity'
                        ) to IT_FINAL_H.

  append value ST_FINAL( ABBR = 'PIC'
                          ABBR_TEXT = 'Paid-in Capital'
                        ) to IT_FINAL_H.


  perform BUILD_HEADER_TABLE tables LT_ABBR using 'SC'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'LTL'.

  append value ST_FINAL( ABBR = 'TPIC'
                         ABBR_TEXT = 'Total Paid-in Capital'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'SR'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'SP'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'RR'.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'RE'.

  append value ST_FINAL( ABBR = 'TRE'
                         ABBR_TEXT = 'Total Retained Earnings'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RE' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RE' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RE' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RE' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RE' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RE' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RE' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RE' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RE' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RE' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RE' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'RE' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'AGL'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'RUGL'.


  append value ST_FINAL( ABBR = 'TEQ'
                         ABBR_TEXT = 'Total Equity'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' or ABBR =  'SR'  or ABBR =  'SP' or
                                                                                                             ABBR = 'RR' or ABBR =  'RE'  or ABBR = 'AGL' or
                                                                                                             ABBR =  'RUGL' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' or ABBR =  'SR'  or ABBR =  'SP' or
                                                                                                             ABBR = 'RR' or ABBR =  'RE'  or ABBR = 'AGL' or
                                                                                                             ABBR =  'RUGL' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' or ABBR =  'SR'  or ABBR =  'SP' or
                                                                                                             ABBR = 'RR' or ABBR =  'RE'  or ABBR = 'AGL' or
                                                                                                             ABBR =  'RUGL' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' or ABBR =  'SR'  or ABBR =  'SP' or
                                                                                                             ABBR = 'RR' or ABBR =  'RE'  or ABBR = 'AGL' or
                                                                                                             ABBR =  'RUGL' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' or ABBR =  'SR'  or ABBR =  'SP' or
                                                                                                             ABBR = 'RR' or ABBR =  'RE'  or ABBR = 'AGL' or
                                                                                                             ABBR =  'RUGL' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' or ABBR =  'SR'  or ABBR =  'SP' or
                                                                                                             ABBR = 'RR' or ABBR =  'RE'  or ABBR = 'AGL' or
                                                                                                             ABBR =  'RUGL' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' or ABBR =  'SR'  or ABBR =  'SP' or
                                                                                                             ABBR = 'RR' or ABBR =  'RE'  or ABBR = 'AGL' or
                                                                                                             ABBR =  'RUGL' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' or ABBR =  'SR'  or ABBR =  'SP' or
                                                                                                             ABBR = 'RR' or ABBR =  'RE'  or ABBR = 'AGL' or
                                                                                                             ABBR =  'RUGL' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' or ABBR =  'SR'  or ABBR =  'SP' or
                                                                                                             ABBR = 'RR' or ABBR =  'RE'  or ABBR = 'AGL' or
                                                                                                             ABBR =  'RUGL' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' or ABBR =  'SR'  or ABBR =  'SP' or
                                                                                                             ABBR = 'RR' or ABBR =  'RE'  or ABBR = 'AGL' or
                                                                                                             ABBR =  'RUGL' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' or ABBR =  'SR'  or ABBR =  'SP' or
                                                                                                             ABBR = 'RR' or ABBR =  'RE'  or ABBR = 'AGL' or
                                                                                                             ABBR =  'RUGL' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'SC' or ABBR =  'SR'  or ABBR =  'SP' or
                                                                                                             ABBR = 'RR' or ABBR =  'RE'  or ABBR = 'AGL' or
                                                                                                             ABBR =  'RUGL' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.


  append value ST_FINAL( ABBR = 'TLEQ'
                         ABBR_TEXT = 'Total Liabilities + Equity'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT' or
                                                                                                             ABBR = 'SC' or ABBR =  'SR'  or ABBR =  'SP' or
                                                                                                             ABBR = 'RR' or ABBR =  'RE'  or ABBR = 'AGL' or
                                                                                                             ABBR =  'RUGL' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'ROULL' or ABBR =  'LTL'  or ABBR =  'AP' or
                                                                                                             ABBR = 'ADRP' or ABBR =  'INTCD'  or ABBR = 'SPA' or
                                                                                                             ABBR =  'VAT'  or ABBR =  'EOSB' or
                                                                                                             ABBR = 'OTHA' or ABBR =  'STL'  or ABBR =  'WHT' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.

  ""-- to be uncommented ""
**  READ TABLE it_final_h ASSIGNING FIELD-SYMBOL(<fs_h>) WITH KEY abbr = 'NCA'.
**  IF sy-subrc = 0.
**    DATA(r_abbr) = VALUE ltr_abbr( ( 'TNCA' ) ).
**    LOOP AT it_final_h INTO DATA(lsss) WHERE abbr IN r_abbr.
**
**    ENDLOOP.
**    READ TABLE it_final_h INTO DATA(ls_f) WITH KEY 'TNCA'.
**    IF sy-subrc = 0.
**      <fs_h>-jan = ls_f-jan.
**      <fs_h>-feb = ls_f-feb.
**      <fs_h>-mar = ls_f-mar.
**      <fs_h>-apr = ls_f-apr.
**      <fs_h>-may = ls_f-may.
**      <fs_h>-jun = ls_f-jun.
**      <fs_h>-jul = ls_f-jul.
**      <fs_h>-aug = ls_f-aug.
**      <fs_h>-sep = ls_f-sep.
**      <fs_h>-oct = ls_f-oct.
**      <fs_h>-nov = ls_f-nov.
**      <fs_h>-dec = ls_f-dec.
**    ENDIF.
**  ENDIF.
  ""-- to be uncommented ""

endform.
*&---------------------------------------------------------------------*
*& Form set_layout
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      <-- GR_TREE
*&---------------------------------------------------------------------*
form SET_LAYOUT  changing P_GR_TREE type ref to CL_SALV_TREE.

  data(LR_LAYOUT) = P_GR_TREE->GET_LAYOUT( ).
  data(LS_KEY) = value SALV_S_LAYOUT_KEY( REPORT = SY-REPID ).

  LR_LAYOUT->SET_KEY( LS_KEY ).
  LR_LAYOUT->SET_DEFAULT( ABAP_TRUE ).
  LR_LAYOUT->SET_SAVE_RESTRICTION( IF_SALV_C_LAYOUT=>RESTRICT_NONE ).

endform.
*&---------------------------------------------------------------------*
*& Form register_events
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      <-- GR_TREE
*&---------------------------------------------------------------------*
form REGISTER_EVENTS  changing P_GR_TREE type ref to CL_SALV_TREE.

  data(LR_EVENTS) = P_GR_TREE->GET_EVENT( ).

  data(GR_EVENT) = new LCL_HANDLE_EVENTS( ).

  set handler GR_EVENT->ON_USER_COMMAND for LR_EVENTS.

endform.
*&---------------------------------------------------------------------*
*& Form add_cc_line
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LS_CC
*&      --> L_ABBR_ITEM
*&      --> L_ABBR_CC
*&---------------------------------------------------------------------*
form ADD_CC_LINE  using P_LS type ST_FINAL
                        P_L_ABBR_ITEM
               changing P_L_ABBR_CC.

  data(L_NODES) = GR_TREE->GET_NODES( ).

  try.

      data(L_NODE) = L_NODES->ADD_NODE( RELATED_NODE = P_L_ABBR_ITEM
                                          RELATIONSHIP = CL_GUI_COLUMN_TREE=>RELAT_LAST_CHILD ).


      data(L_TEXT) = 'CC' && '-' && | | && P_LS-KOSTL.
      L_NODE->SET_TEXT( conv LVC_VALUE( L_TEXT ) ).

      data: LS_FINAL type ST_FINAL.
      LS_FINAL = P_LS.
*      LS_FINAL-ABBR = '3'.

      L_NODE->SET_DATA_ROW( LS_FINAL ).

      P_L_ABBR_CC = L_NODE->GET_KEY( ).

    catch CX_SALV_MSG.

  endtry.
endform.
*&---------------------------------------------------------------------*
*& Form add_cp_line
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LS_CP
*&      --> L_ABBR_CC
*&      <-- L_ABBR_PC
*&---------------------------------------------------------------------*
form ADD_CP_LINE  using    P_LS type ST_FINAL
                           P_L_ABBR_CC
                  changing P_L_ABBR_CP.

  data(L_NODES) = GR_TREE->GET_NODES( ).

  try.

      data(L_NODE) = L_NODES->ADD_NODE( RELATED_NODE = P_L_ABBR_CC
                                          RELATIONSHIP = CL_GUI_COLUMN_TREE=>RELAT_LAST_CHILD ).


      data(L_TEXT) = 'PC' && '-' && | | && P_LS-PRCTR.
      L_NODE->SET_TEXT( conv LVC_VALUE( L_TEXT ) ).

      data: LS_FINAL type ST_FINAL.
      LS_FINAL = P_LS.
*      LS_FINAL-ABBR = '4'.

      L_NODE->SET_DATA_ROW( LS_FINAL ).

      P_L_ABBR_CP = L_NODE->GET_KEY( ).

    catch CX_SALV_MSG.

  endtry.

endform.
*&---------------------------------------------------------------------*
*& Form test
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LT_TEMP_BS_CP
*&---------------------------------------------------------------------*
form TEST  tables   P_LT_TEMP_BS_CP.

endform.
*&---------------------------------------------------------------------*
*& Form build_cc_table
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LT_TEMP_BS_CC
*&---------------------------------------------------------------------*
form BUILD_CC_TABLE  tables   LT_TEMP_BS_CC.

endform.
*&---------------------------------------------------------------------*
*& Form build_cfl
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LT_ABBR
*&---------------------------------------------------------------------*
form BUILD_CFL  tables   LT_ABBR structure ZFI_RPT_GL_ABBR.

  append value ST_FINAL( ABBR = 'ADF'
                         ABBR_TEXT = 'Adjustment For'
                       ) to IT_FINAL_H.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'DAA'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'IMP'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'GLSFA'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'FCROU'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'II'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'PDD'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'UFEL'.

  append value ST_FINAL( ABBR = 'OPBWC'
                         ABBR_TEXT = 'Total Property Plant & Equipment'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'DAA' or ABBR =  'IMP'  or ABBR =  'GLSFA' or
                                                                                                             ABBR = 'FCROU' or ABBR = 'II' or ABBR = 'PDD' or
                                                                                                             ABBR = 'UFEL' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'DAA' or ABBR =  'IMP'  or ABBR =  'GLSFA' or
                                                                                                             ABBR = 'FCROU' or ABBR = 'II' or ABBR = 'PDD' or
                                                                                                             ABBR = 'UFEL' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'DAA' or ABBR =  'IMP'  or ABBR =  'GLSFA' or
                                                                                                             ABBR = 'FCROU' or ABBR = 'II' or ABBR = 'PDD' or
                                                                                                             ABBR = 'UFEL' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'DAA' or ABBR =  'IMP'  or ABBR =  'GLSFA' or
                                                                                                             ABBR = 'FCROU' or ABBR = 'II' or ABBR = 'PDD' or
                                                                                                             ABBR = 'UFEL' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'DAA' or ABBR =  'IMP'  or ABBR =  'GLSFA' or
                                                                                                             ABBR = 'FCROU' or ABBR = 'II' or ABBR = 'PDD' or
                                                                                                             ABBR = 'UFEL' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'DAA' or ABBR =  'IMP'  or ABBR =  'GLSFA' or
                                                                                                             ABBR = 'FCROU' or ABBR = 'II' or ABBR = 'PDD' or
                                                                                                             ABBR = 'UFEL' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'DAA' or ABBR =  'IMP'  or ABBR =  'GLSFA' or
                                                                                                             ABBR = 'FCROU' or ABBR = 'II' or ABBR = 'PDD' or
                                                                                                             ABBR = 'UFEL' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'DAA' or ABBR =  'IMP'  or ABBR =  'GLSFA' or
                                                                                                             ABBR = 'FCROU' or ABBR = 'II' or ABBR = 'PDD' or
                                                                                                             ABBR = 'UFEL' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'DAA' or ABBR =  'IMP'  or ABBR =  'GLSFA' or
                                                                                                             ABBR = 'FCROU' or ABBR = 'II' or ABBR = 'PDD' or
                                                                                                             ABBR = 'UFEL' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'DAA' or ABBR =  'IMP'  or ABBR =  'GLSFA' or
                                                                                                             ABBR = 'FCROU' or ABBR = 'II' or ABBR = 'PDD' or
                                                                                                             ABBR = 'UFEL' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'DAA' or ABBR =  'IMP'  or ABBR =  'GLSFA' or
                                                                                                             ABBR = 'FCROU' or ABBR = 'II' or ABBR = 'PDD' or
                                                                                                             ABBR = 'UFEL' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'DAA' or ABBR =  'IMP'  or ABBR =  'GLSFA' or
                                                                                                             ABBR = 'FCROU' or ABBR = 'II' or ABBR = 'PDD' or
                                                                                                             ABBR = 'UFEL' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.

  append value ST_FINAL( ABBR = 'CIWP'
                         ABBR_TEXT = 'Changes in working Capital'
                       ) to IT_FINAL_H.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'IDI'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'IDTOR'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'IDP'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'IDTP'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'IDAEO'.

  append value ST_FINAL( ABBR = 'CGFP'
                         ABBR_TEXT = 'Cash Generated from Operations'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.


  perform BUILD_HEADER_TABLE tables LT_ABBR using 'ITP'.

  append value ST_FINAL( ABBR = 'NCFOA'
                         ABBR_TEXT = 'Net cash from operating activities'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO' or ABBR = 'ITP' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO' or ABBR = 'ITP' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO' or ABBR = 'ITP' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO' or ABBR = 'ITP' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO' or ABBR = 'ITP' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO' or ABBR = 'ITP' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO' or ABBR = 'ITP' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO' or ABBR = 'ITP' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.


  append value ST_FINAL( ABBR = 'CFFIA'
                         ABBR_TEXT = 'Cash Flows from Investing Activities'
                       ) to IT_FINAL_H.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'PPPEC'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'PPPE'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'PSPPE'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'PIA'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'LG'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'IR'.

  append value ST_FINAL( ABBR = 'NCIA'
                         ABBR_TEXT = 'Net cash used in investing activities'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.


  append value ST_FINAL( ABBR = 'CFFFA'
                         ABBR_TEXT = 'Cash Flows from Financing Activities'
                       ) to IT_FINAL_H.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'PFB'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'ROB'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'LP'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'CAPC'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'DP'.
  perform BUILD_HEADER_TABLE tables LT_ABBR using 'IP'.

  append value ST_FINAL( ABBR = 'NCFFA'
                         ABBR_TEXT = 'Net cash from/(used in) financing activities'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.


  append value ST_FINAL( ABBR = 'NIDCE'
                         ABBR_TEXT = 'Net increase/(decrease) in cash and cash equivalents'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.

  perform BUILD_HEADER_TABLE tables LT_ABBR using 'OCCE'.

  append value ST_FINAL( ABBR = 'CCCE'
                         ABBR_TEXT = 'Closing cash and cash equivalents'
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' or
                                                                                                             ABBR = 'OCCE' )
                                                    next X = X + LF-JAN )

                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' or
                                                                                                             ABBR = 'OCCE' )
                                                    next X = X + LF-FEB )

                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' or
                                                                                                             ABBR = 'OCCE' )
                                                    next X = X + LF-MAR )

                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' or
                                                                                                             ABBR = 'OCCE' )
                                                    next X = X + LF-APR )

                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' or
                                                                                                             ABBR = 'OCCE' )
                                                    next X = X + LF-MAY )

                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' or
                                                                                                             ABBR = 'OCCE' )
                                                    next X = X + LF-JUN )

                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' or
                                                                                                             ABBR = 'OCCE' )
                                                    next X = X + LF-JUL )

                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' or
                                                                                                             ABBR = 'OCCE' )
                                                    next X = X + LF-AUG )

                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' or
                                                                                                             ABBR = 'OCCE' )
                                                    next X = X + LF-SEP )

                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' or
                                                                                                             ABBR = 'OCCE' )
                                                    next X = X + LF-OCT )

                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' or
                                                                                                             ABBR = 'OCCE' )
                                                    next X = X + LF-NOV )

                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I  where ( ABBR = 'IDI' or ABBR =  'IDTOR'  or ABBR =  'IDP' or
                                                                                                             ABBR = 'IDTP' or ABBR = 'IDAEO'  or ABBR = 'ITP'  or
                                                                                                             ABBR = 'PPPEC' or ABBR =  'PPPE'  or ABBR =  'PSPPE' or
                                                                                                             ABBR = 'PIA'   or ABBR = 'LG'  or ABBR = 'IR' or
                                                                                                             ABBR = 'PFB' or ABBR =  'ROB'  or ABBR =  'LP' or
                                                                                                             ABBR = 'CAPC'   or ABBR = 'DP'  or ABBR = 'IP' or
                                                                                                             ABBR = 'OCCE' )
                                                    next X = X + LF-DEC )

                       ) to IT_FINAL_H.

endform.
*&---------------------------------------------------------------------*
*& Form build_head_tab_open_min_close
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LT_ABBR
*&      --> P_
*&---------------------------------------------------------------------*
form BUILD_HEAD_TAB_OPEN_MIN_CLOSE  tables  P_LT_ABBR structure ZFI_RPT_GL_ABBR
                         using    P_ABBR.

  data(JAN) = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-JAN ).
  data(FEB) = conv FINS_VHCUR12( JAN - reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-FEB ) ).
  data(MAR) = conv FINS_VHCUR12( FEB - reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-MAR ) ).
  data(APR) = conv FINS_VHCUR12( MAR - reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-APR ) ).
  data(MAY) = conv FINS_VHCUR12( APR - reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-MAY ) ).
  data(JUN) = conv FINS_VHCUR12( MAY - reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-JUN ) ).
  data(JUL) = conv FINS_VHCUR12( JUN - reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-JUL ) ).
  data(AUG) = conv FINS_VHCUR12( JUL - reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-AUG ) ).
  data(SEP) = conv FINS_VHCUR12( AUG - reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-SEP ) ).
  data(OCT) = conv FINS_VHCUR12( SEP - reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-OCT ) ).
  data(NOV) = conv FINS_VHCUR12( OCT - reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-NOV ) ).
  data(DEC) = conv FINS_VHCUR12( NOV - reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_I where ( ABBR = P_ABBR ) next X = X + LF-DEC ) ).

  append value ST_FINAL( ABBR = P_ABBR
                         ABBR_TEXT = P_LT_ABBR[ ABBR = P_ABBR ]-ABBR_TEXT
                         JAN = JAN
                         FEB = FEB
                         MAR = MAR
                         APR = APR
                         MAY = MAY
                         JUN = JUN
                         JUL = JUL
                         AUG = AUG
                         SEP = SEP
                         OCT = OCT
                         NOV = NOV
                         DEC = DEC
                       ) to IT_FINAL_H.

endform.
*&---------------------------------------------------------------------*
*& Form build_cfl_item
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LT_ABBR
*&---------------------------------------------------------------------*
form BUILD_CFL_ITEM  tables   P_LT_ABBR structure ZFI_RPT_GL_ABBR.

  loop at IT_FINAL_I assigning field-symbol(<FS_I>).
    <FS_I>-JAN = <FS_I>-JAN.
    <FS_I>-FEB = <FS_I>-JAN - <FS_I>-FEB.
    <FS_I>-MAR = <FS_I>-FEB - <FS_I>-MAR.
    <FS_I>-APR = <FS_I>-MAR - <FS_I>-APR.
    <FS_I>-MAY = <FS_I>-APR - <FS_I>-MAY.
    <FS_I>-JUN = <FS_I>-MAY - <FS_I>-JUN.
    <FS_I>-JUL = <FS_I>-JUN - <FS_I>-JUL.
    <FS_I>-AUG = <FS_I>-JUL - <FS_I>-AUG.
    <FS_I>-SEP = <FS_I>-AUG - <FS_I>-SEP.
    <FS_I>-OCT = <FS_I>-SEP - <FS_I>-OCT.
    <FS_I>-NOV = <FS_I>-OCT - <FS_I>-NOV.
    <FS_I>-DEC = <FS_I>-NOV - <FS_I>-DEC.
  endloop.

endform.
*&---------------------------------------------------------------------*
*& Form build_cfl_item_open_min_close
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LT_ABBR
*&---------------------------------------------------------------------*
form BUILD_CFL_ITEM_OPEN_MIN_CLOSE  tables   P_LT_ABBR structure ZFI_RPT_GL_ABBR.

  loop at IT_FINAL_I assigning field-symbol(<FS_I>) where ABBR eq 'IDI' or ABBR = 'IDTOR'.
    <FS_I>-JAN = <FS_I>-JAN.
    <FS_I>-FEB = <FS_I>-JAN - <FS_I>-FEB.
    <FS_I>-MAR = <FS_I>-FEB - <FS_I>-MAR.
    <FS_I>-APR = <FS_I>-MAR - <FS_I>-APR.
    <FS_I>-MAY = <FS_I>-APR - <FS_I>-MAY.
    <FS_I>-JUN = <FS_I>-MAY - <FS_I>-JUN.
    <FS_I>-JUL = <FS_I>-JUN - <FS_I>-JUL.
    <FS_I>-AUG = <FS_I>-JUL - <FS_I>-AUG.
    <FS_I>-SEP = <FS_I>-AUG - <FS_I>-SEP.
    <FS_I>-OCT = <FS_I>-SEP - <FS_I>-OCT.
    <FS_I>-NOV = <FS_I>-OCT - <FS_I>-NOV.
    <FS_I>-DEC = <FS_I>-NOV - <FS_I>-DEC.
  endloop.

endform.
*&---------------------------------------------------------------------*
*& Form build_cfl_item_close_min_open
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LT_ABBR
*&---------------------------------------------------------------------*
form BUILD_CFL_ITEM_CLOSE_MIN_OPEN  tables   P_LT_ABBR structure ZFI_RPT_GL_ABBR.

  loop at IT_FINAL_I assigning field-symbol(<FS_I>) where ABBR eq 'IDP' or ABBR = 'IDTP' or ABBR = 'IDAEO' or ABBR = 'PFB' or ABBR = 'ROB' or ABBR = 'CAPC'
                                                    or ABBR = 'DP' or ABBR = 'IP' or ABBR = 'OCCE'.
    <FS_I>-JAN = <FS_I>-JAN.
    <FS_I>-FEB = <FS_I>-FEB - <FS_I>-JAN.
    <FS_I>-MAR = <FS_I>-MAR - <FS_I>-FEB.
    <FS_I>-APR = <FS_I>-APR - <FS_I>-MAR.
    <FS_I>-MAY = <FS_I>-MAY - <FS_I>-APR.
    <FS_I>-JUN = <FS_I>-JUN - <FS_I>-MAY.
    <FS_I>-JUL = <FS_I>-JUL - <FS_I>-JUN.
    <FS_I>-AUG = <FS_I>-AUG - <FS_I>-JUL.
    <FS_I>-SEP = <FS_I>-SEP - <FS_I>-AUG.
    <FS_I>-OCT = <FS_I>-OCT - <FS_I>-SEP.
    <FS_I>-NOV = <FS_I>-NOV - <FS_I>-OCT.
    <FS_I>-DEC = <FS_I>-DEC - <FS_I>-NOV.
  endloop.

endform.
*&---------------------------------------------------------------------*
*& Form build_gl_cost_profit_center
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LT_TEMP_BS_CP
*&      --> LT_BSEG_CP
*&      --> LT_ABBR
*&      --> LT_SKAT
*&      --> LT_CSKT
*&      --> LT_CEPCT
*&---------------------------------------------------------------------*
form BUILD_GL_COST_PROFIT_CENTER  tables   LT_TEMP_BS_CP structure ZST_BSEG_CP
                                           LT_BSEG_CP structure ZST_BSEG_CP
                                           LT_BSEG_CP_C structure ZST_BSEG_CP
                                           LT_ABBR structure ZFI_RPT_GL_ABBR
                                           LT_SKAT structure SKAT
                                           LT_CSKT structure CSKT
                                           LT_CEPCT structure CEPCT.

  ""--- for GL -> cost center -> profit center without Functional Area
  loop at LT_TEMP_BS_CP into data(LS_BSEG_CP) where FKBER ne '1200' and FKBER ne '1400' AND fkber NE '1300'.
    read table LT_CSKT into data(LS_CSKT) with key KOSTL = LS_BSEG_CP-KOSTL.
    read table LT_CEPCT into data(LS_CEPCT) with key PRCTR = LS_BSEG_CP-PRCTR.

    append value ST_FINAL( ABBR = LS_BSEG_CP-ABBR
                           ABBR_TEXT = LT_ABBR[ ABBR = LS_BSEG_CP-ABBR ]-ABBR_TEXT
                           GL = LS_BSEG_CP-HKONT
                           GL_TEXT = LT_SKAT[ SAKNR = LS_BSEG_CP-HKONT ]-TXT50
                           KOSTL = LS_BSEG_CP-KOSTL
                           KTEXT = LS_CSKT-LTEXT
                           PRCTR = LS_BSEG_CP-PRCTR
                           LTEXT = LS_CEPCT-LTEXT
                           FKBER = LS_BSEG_CP-FKBER
                           JAN = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '1' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           FEB = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '2' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MAR = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '3' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           APR = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '4' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MAY = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '5' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JUN = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '6' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JUL = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '7' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           AUG = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '8' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           SEP = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '9' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           OCT = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '10' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           NOV = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '11' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           DEC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '12' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           bal_carry_fwd = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          H_MONAT IS INITIAL )
                                                                next X = X + BS2-DMBTR )

                           JANC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '1' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           FEBC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '2' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MARC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '3' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           APRC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '4' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MAYC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '5' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JUNC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '6' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JULC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '7' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           AUGC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '8' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           SEPC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '9' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           OCTC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '10' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           NOVC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '11' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           DECC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '12' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           bal_carry_fwd_c = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          H_MONAT IS INITIAL )
                                                                next X = X + BS2-DMBTR )

                           ) to IT_FINAL_CP.

    clear: LS_CSKT, LS_CEPCT.
  endloop.

  ""-- FOR GL -> Cost Center -> Profit Center wiht functional area
  loop at LT_TEMP_BS_CP into LS_BSEG_CP where FKBER eq '1200' or FKBER eq '1400' or fkber eq '1300'.
    read table LT_CSKT into LS_CSKT with key KOSTL = LS_BSEG_CP-KOSTL.
    read table LT_CEPCT into LS_CEPCT with key PRCTR = LS_BSEG_CP-PRCTR.

    append value ST_FINAL( ABBR = LS_BSEG_CP-ABBR
                           ABBR_TEXT = LT_ABBR[ ABBR = LS_BSEG_CP-ABBR ]-ABBR_TEXT
                           GL = LS_BSEG_CP-HKONT
                           GL_TEXT = LT_SKAT[ SAKNR = LS_BSEG_CP-HKONT ]-TXT50
                           KOSTL = LS_BSEG_CP-KOSTL
                           KTEXT = LS_CSKT-LTEXT
                           PRCTR = LS_BSEG_CP-PRCTR
                           LTEXT = LS_CEPCT-LTEXT
                           FKBER = LS_BSEG_CP-FKBER
                           JAN = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '1' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           FEB = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '2' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MAR = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '3' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           APR = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '4' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MAY = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '5' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JUN = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '6' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JUL = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '7' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           AUG = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '8' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           SEP = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '9' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           OCT = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '10' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )
                           NOV = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '11' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           DEC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '12' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           bal_carry_fwd = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT IS INITIAL )
                                                                next X = X + BS2-DMBTR )



                           ""- comparison data
                           JANC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '1' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           FEBC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '2' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MARC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '3' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           APRC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '4' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MAYC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '5' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JUNC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '6' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JULC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '7' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           AUGC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '8' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           SEPC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '9' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           OCTC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '10' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           NOVC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '11' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           DECC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '12' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           bal_carry_fwd_C = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT IS INITIAL )
                                                                next X = X + BS2-DMBTR )

                           ) to IT_FINAL_CP.

    clear: LS_CSKT, LS_CEPCT.
  endloop.

  loop at IT_FINAL_CP assigning field-symbol(<FS_CP>).

    if not '001' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CP>-JAN. endif.
    if not '002' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CP>-FEB. endif.
    if not '003' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CP>-MAR. endif.
    if not '004' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CP>-APR. endif.
    if not '005' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CP>-MAY. endif.
    if not '006' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CP>-JUN. endif.
    if not '007' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CP>-JUL. endif.
    if not '008' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CP>-AUG. endif.
    if not '009' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CP>-SEP. endif.
    if not '010' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CP>-OCT. endif.
    if not '011' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CP>-NOV. endif.
    if not '012' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CP>-DEC. endif.

    if not '001' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CP>-JANC. endif.
    if not '002' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CP>-FEBC. endif.
    if not '003' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CP>-MARC. endif.
    if not '004' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CP>-APRC. endif.
    if not '005' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CP>-MAYC. endif.
    if not '006' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CP>-JUNC. endif.
    if not '007' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CP>-JULC. endif.
    if not '008' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CP>-AUGC. endif.
    if not '009' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CP>-SEPC. endif.
    if not '010' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CP>-OCTC. endif.
    if not '011' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CP>-NOVC. endif.
    if not '012' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CP>-DECC. endif.

    <FS_CP>-ACTUALS_YTD = <FS_CP>-JAN +
                         <FS_CP>-FEB +
                         <FS_CP>-MAR +
                         <FS_CP>-APR +
                         <FS_CP>-MAY +
                         <FS_CP>-JUN +
                         <FS_CP>-JUL +
                         <FS_CP>-AUG +
                         <FS_CP>-SEP +
                         <FS_CP>-OCT +
                         <FS_CP>-NOV +
                         <FS_CP>-DEC .

    <FS_CP>-ACTUALS_YTDC = <FS_CP>-JANC +
                         <FS_CP>-FEBC +
                         <FS_CP>-MARC +
                         <FS_CP>-APRC +
                         <FS_CP>-MAYC +
                         <FS_CP>-JUNC +
                         <FS_CP>-JULC +
                         <FS_CP>-AUGC +
                         <FS_CP>-SEPC +
                         <FS_CP>-OCTC +
                         <FS_CP>-NOVC +
                         <FS_CP>-DECC .

  endloop.

endform.
*&---------------------------------------------------------------------*
*& Form build_gl_cost_center
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LT_TEMP_BS_CC
*&      --> LT_BSEG_CP
*&      --> LT_ABBR
*&      --> LT_SKAT
*&      --> LT_CSKT
*&---------------------------------------------------------------------*
form BUILD_GL_COST_CENTER  tables   LT_TEMP_BS_CC structure ZST_BSEG_CP
                                    LT_BSEG_CP structure ZST_BSEG_CP
                                    LT_BSEG_CP_C structure ZST_BSEG_CP
                                    LT_ABBR structure ZFI_RPT_GL_ABBR
                                    LT_SKAT structure SKAT
                                    LT_CSKT structure CSKT.

  ""-- For GL -> Cost Center Wise without functional area
  loop at LT_TEMP_BS_CC into data(LS_BSEG_CP) where FKBER ne '1200' and FKBER ne '1400' AND FKBER ne '1300'.
    read table LT_CSKT into data(LS_CSKT) with key KOSTL = LS_BSEG_CP-KOSTL.

    append value ST_FINAL( ABBR = LS_BSEG_CP-ABBR
                           ABBR_TEXT = LT_ABBR[ ABBR = LS_BSEG_CP-ABBR ]-ABBR_TEXT
                           GL = LS_BSEG_CP-HKONT
                           GL_TEXT = LT_SKAT[ SAKNR = LS_BSEG_CP-HKONT ]-TXT50
                           KOSTL = LS_BSEG_CP-KOSTL
                           KTEXT = LS_CSKT-LTEXT
                           FKBER = LS_BSEG_CP-FKBER
*                             prctr = ls_bseg_cp-prctr
*                             ltext = ls_cepct-ltext
                           JAN = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '1' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           FEB = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '2' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MAR = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '3' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           APR = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '4' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MAY = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '5' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JUN = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '6' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JUL = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '7' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           AUG = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '8' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           SEP = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '9' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           OCT = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '10' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           NOV = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '11' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           DEC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '12' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           bal_carry_fwd = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT IS INITIAL )
                                                                next X = X + BS2-DMBTR )

                           JANC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '1' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           FEBC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '2' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MARC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '3' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           APRC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '4' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MAYC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '5' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JUNC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '6' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JULC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '7' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           AUGC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '8' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           SEPC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '9' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           OCTC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '10' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           NOVC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '11' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           DECC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '12' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           bal_carry_fwd_c = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT IS INITIAL )
                                                                next X = X + BS2-DMBTR )

                           ) to IT_FINAL_CC.

    clear: LS_CSKT.
  endloop.

  ""-- For GL -> Cost Center Data with functional Area
  loop at LT_TEMP_BS_CC into LS_BSEG_CP where FKBER eq '1200' or FKBER eq '1400' or FKBER eq '1300'.
    read table LT_CSKT into LS_CSKT with key KOSTL = LS_BSEG_CP-KOSTL.

    append value ST_FINAL( ABBR = LS_BSEG_CP-ABBR
                           ABBR_TEXT = LT_ABBR[ ABBR = LS_BSEG_CP-ABBR ]-ABBR_TEXT
                           GL = LS_BSEG_CP-HKONT
                           GL_TEXT = LT_SKAT[ SAKNR = LS_BSEG_CP-HKONT ]-TXT50
                           KOSTL = LS_BSEG_CP-KOSTL
                           KTEXT = LS_CSKT-LTEXT
                           FKBER = LS_BSEG_CP-FKBER
*                             prctr = ls_bseg_cp-prctr
*                             ltext = ls_cepct-ltext
                           JAN = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '1' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           FEB = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '2' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MAR = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '3' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           APR = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '4' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MAY = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '5' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JUN = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '6' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JUL = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '7' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           AUG = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '8' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           SEP = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '9' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           OCT = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '10' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           NOV = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '11' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           DEC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '12' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           bal_carry_fwd = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT IS INITIAL )
                                                                next X = X + BS2-DMBTR )

                           JANC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '1' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           FEBC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '2' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MARC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '3' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           APRC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '4' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MAYC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '5' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JUNC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '6' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JULC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '7' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           AUGC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '8' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           SEPC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '9' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           OCTC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '10' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           NOVC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '11' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           DECC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                          prctr = ls_bseg_cp-prctr AND
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '12' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           bal_carry_fwd_C = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_c where ( HKONT = LS_BSEG_CP-HKONT and
                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
*                                                                                                            prctr = ls_bseg_cp-prctr AND
                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT IS INITIAL )
                                                                next X = X + BS2-DMBTR )

                           ) to IT_FINAL_CC.

    clear: LS_CSKT.
  endloop.

  loop at IT_FINAL_CC assigning field-symbol(<FS_CC>).

    if not '001' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CC>-JAN. endif.
    if not '002' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CC>-FEB. endif.
    if not '003' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CC>-MAR. endif.
    if not '004' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CC>-APR. endif.
    if not '005' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CC>-MAY. endif.
    if not '006' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CC>-JUN. endif.
    if not '007' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CC>-JUL. endif.
    if not '008' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CC>-AUG. endif.
    if not '009' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CC>-SEP. endif.
    if not '010' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CC>-OCT. endif.
    if not '011' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CC>-NOV. endif.
    if not '012' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_CC>-DEC. endif.

    if not '001' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CC>-JANC. endif.
    if not '002' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CC>-FEBC. endif.
    if not '003' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CC>-MARC. endif.
    if not '004' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CC>-APRC. endif.
    if not '005' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CC>-MAYC. endif.
    if not '006' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CC>-JUNC. endif.
    if not '007' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CC>-JULC. endif.
    if not '008' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CC>-AUGC. endif.
    if not '009' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CC>-SEPC. endif.
    if not '010' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CC>-OCTC. endif.
    if not '011' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CC>-NOVC. endif.
    if not '012' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_CC>-DECC. endif.

    <FS_CC>-ACTUALS_YTD = <FS_CC>-JAN +
                         <FS_CC>-FEB +
                         <FS_CC>-MAR +
                         <FS_CC>-APR +
                         <FS_CC>-MAY +
                         <FS_CC>-JUN +
                         <FS_CC>-JUL +
                         <FS_CC>-AUG +
                         <FS_CC>-SEP +
                         <FS_CC>-OCT +
                         <FS_CC>-NOV +
                         <FS_CC>-DEC .

    <FS_CC>-ACTUALS_YTDC = <FS_CC>-JANC +
                         <FS_CC>-FEBC +
                         <FS_CC>-MARC +
                         <FS_CC>-APRC +
                         <FS_CC>-MAYC +
                         <FS_CC>-JUNC +
                         <FS_CC>-JULC +
                         <FS_CC>-AUGC +
                         <FS_CC>-SEPC +
                         <FS_CC>-OCTC +
                         <FS_CC>-NOVC +
                         <FS_CC>-DECC .

  endloop.

endform.
*&---------------------------------------------------------------------*
*& Form build_gl_profit_center
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LT_TEMP_BS_PC
*&      --> LT_BSEG_CP
*&      --> LT_ABBR
*&      --> LT_SKAT
*&      --> LT_CEPCT
*&---------------------------------------------------------------------*
form BUILD_GL_PROFIT_CENTER  tables   LT_TEMP_BS_PC structure ZST_BSEG_CP
                                      LT_BSEG_CP structure ZST_BSEG_CP
                                      LT_BSEG_CP_C structure ZST_BSEG_CP
                                      LT_ABBR structure ZFI_RPT_GL_ABBR
                                      LT_SKAT structure SKAT
                                      LT_CEPCT structure CEPCT.

  ""-- For GL -> Profit Center Wise without functional area
  loop at LT_TEMP_BS_PC into data(LS_BSEG_CP) where FKBER ne '1200' and FKBER ne '1400' and FKBER ne '1300'.
    read table LT_CEPCT into data(LS_CEPCT) with key PRCTR = LS_BSEG_CP-PRCTR.

    append value ST_FINAL( ABBR = LS_BSEG_CP-ABBR
                           ABBR_TEXT = LT_ABBR[ ABBR = LS_BSEG_CP-ABBR ]-ABBR_TEXT
                           GL = LS_BSEG_CP-HKONT
                           GL_TEXT = LT_SKAT[ SAKNR = LS_BSEG_CP-HKONT ]-TXT50
*                             kostl = ls_bseg_cp-kostl
*                             ktext = ls_cskt-ltext
                           PRCTR = LS_BSEG_CP-PRCTR
                           LTEXT = LS_CEPCT-LTEXT
                           JAN = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '1' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           FEB = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '2' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MAR = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '3' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           APR = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '4' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MAY = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '5' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JUN = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '6' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JUL = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '7' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           AUG = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '8' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           SEP = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '9' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           OCT = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '10' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           NOV = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '11' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           DEC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '12' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           bal_carry_fwd = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                            prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT IS INITIAL )
                                                                next X = X + BS2-DMBTR )

                           JANC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '1' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           FEBC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '2' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MARC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '3' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           APRC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '4' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MAYC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '5' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JUNC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '6' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JULC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '7' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           AUGC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '8' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           SEPC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '9' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           OCTC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '10' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           NOVC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '11' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           DECC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT = '12' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           bal_carry_fwd_C = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                            prctr = ls_bseg_cp-prctr AND
*                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT IS INITIAL )
                                                                next X = X + BS2-DMBTR )

                           ) to IT_FINAL_PC.

    clear: LS_CEPCT.
  endloop.

  ""-- For GL -> Profit Center Wise Data with functional Area
  loop at LT_TEMP_BS_PC into LS_BSEG_CP where FKBER eq '1200' or FKBER eq '1400' or FKBER eq '1300'.
    read table LT_CEPCT into LS_CEPCT with key PRCTR = LS_BSEG_CP-PRCTR.

    append value ST_FINAL( ABBR = LS_BSEG_CP-ABBR
                           ABBR_TEXT = LT_ABBR[ ABBR = LS_BSEG_CP-ABBR ]-ABBR_TEXT
                           GL = LS_BSEG_CP-HKONT
                           GL_TEXT = LT_SKAT[ SAKNR = LS_BSEG_CP-HKONT ]-TXT50
*                             kostl = ls_bseg_cp-kostl
*                             ktext = ls_cskt-ltext
                           PRCTR = LS_BSEG_CP-PRCTR
                           LTEXT = LS_CEPCT-LTEXT
                           JAN = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '1' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           FEB = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '2' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MAR = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '3' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           APR = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '4' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MAY = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '5' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JUN = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '6' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JUL = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '7' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           AUG = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '8' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           SEP = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '9' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           OCT = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '10' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           NOV = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '11' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           DEC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                            kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                          FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '12' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           bal_carry_fwd = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                            prctr = ls_bseg_cp-prctr AND
                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT IS INITIAL )
                                                                next X = X + BS2-DMBTR )

                           JANC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '1' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           FEBC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '2' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MARC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '3' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           APRC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '4' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           MAYC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '5' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JUNC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '6' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           JULC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '7' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           AUGC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '8' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           SEPC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '9' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           OCTC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '10' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           NOVC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '11' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           DECC = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_C where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          kostl = ls_bseg_cp-kostl AND
                                                                                                          PRCTR = LS_BSEG_CP-PRCTR and
                                                                                                            FKBER = LS_BSEG_CP-FKBER and
                                                                                                          H_MONAT = '12' )
*                                                              next X = cond #( when BS2-SHKZG eq 'S' then X + BS2-DMBTR
*                                                                               when BS2-SHKZG eq 'H' then X - BS2-DMBTR ) )
                                                                next X = X + BS2-DMBTR )

                           bal_carry_fwd_C = reduce FINS_VHCUR12( init X  type FINS_VHCUR12 for BS2 in LT_BSEG_CP_c where ( HKONT = LS_BSEG_CP-HKONT and
*                                                                                                          KOSTL = LS_BSEG_CP-KOSTL and
                                                                                                            prctr = ls_bseg_cp-prctr AND
                                                                                                            fkber = ls_bseg_cp-fkber AND
                                                                                                          H_MONAT IS INITIAL )
                                                                next X = X + BS2-DMBTR )

                           ) to IT_FINAL_PC.

    clear: LS_CEPCT.
  endloop.

  loop at IT_FINAL_PC assigning field-symbol(<FS_PC>).

    if not '001' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_PC>-JAN. endif.
    if not '002' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_PC>-FEB. endif.
    if not '003' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_PC>-MAR. endif.
    if not '004' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_PC>-APR. endif.
    if not '005' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_PC>-MAY. endif.
    if not '006' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_PC>-JUN. endif.
    if not '007' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_PC>-JUL. endif.
    if not '008' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_PC>-AUG. endif.
    if not '009' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_PC>-SEP. endif.
    if not '010' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_PC>-OCT. endif.
    if not '011' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_PC>-NOV. endif.
    if not '012' between S_PERIOD-LOW and S_PERIOD-HIGH. clear: <FS_PC>-DEC. endif.

    if not '001' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_PC>-JANC. endif.
    if not '002' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_PC>-FEBC. endif.
    if not '003' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_PC>-MARC. endif.
    if not '004' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_PC>-APRC. endif.
    if not '005' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_PC>-MAYC. endif.
    if not '006' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_PC>-JUNC. endif.
    if not '007' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_PC>-JULC. endif.
    if not '008' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_PC>-AUGC. endif.
    if not '009' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_PC>-SEPC. endif.
    if not '010' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_PC>-OCTC. endif.
    if not '011' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_PC>-NOVC. endif.
    if not '012' between S_CPER-LOW and S_CPER-HIGH. clear: <FS_PC>-DECC. endif.

    <FS_PC>-ACTUALS_YTD = <FS_PC>-JAN +
                         <FS_PC>-FEB +
                         <FS_PC>-MAR +
                         <FS_PC>-APR +
                         <FS_PC>-MAY +
                         <FS_PC>-JUN +
                         <FS_PC>-JUL +
                         <FS_PC>-AUG +
                         <FS_PC>-SEP +
                         <FS_PC>-OCT +
                         <FS_PC>-NOV +
                         <FS_PC>-DEC .

    <FS_PC>-ACTUALS_YTDC = <FS_PC>-JANC +
                         <FS_PC>-FEBC +
                         <FS_PC>-MARC +
                         <FS_PC>-APRC +
                         <FS_PC>-MAYC +
                         <FS_PC>-JUNC +
                         <FS_PC>-JULC +
                         <FS_PC>-AUGC +
                         <FS_PC>-SEPC +
                         <FS_PC>-OCTC +
                         <FS_PC>-NOVC +
                         <FS_PC>-DECC .
  endloop.

endform.
*&---------------------------------------------------------------------*
*& Form add_pc_line
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LS_PC
*&      --> L_ABBR_ITEM
*&      <-- L_ABBR_PC
*&---------------------------------------------------------------------*
form ADD_PC_LINE  using    P_LS type ST_FINAL
                           P_L_ABBR_ITEM
                  changing P_L_ABBR_PC.

  data(L_NODES) = GR_TREE->GET_NODES( ).

  try.

      data(L_NODE) = L_NODES->ADD_NODE( RELATED_NODE = P_L_ABBR_ITEM
                                          RELATIONSHIP = CL_GUI_COLUMN_TREE=>RELAT_LAST_CHILD ).


      data(L_TEXT) = 'PC' && '-' && | | && P_LS-PRCTR.
      L_NODE->SET_TEXT( conv LVC_VALUE( L_TEXT ) ).

      data: LS_FINAL type ST_FINAL.
      LS_FINAL = P_LS.
*      LS_FINAL-ABBR = '3'.

      L_NODE->SET_DATA_ROW( LS_FINAL ).

      P_L_ABBR_PC = L_NODE->GET_KEY( ).

    catch CX_SALV_MSG.

  endtry.

endform.
*&---------------------------------------------------------------------*
*& Form build_header_from_header
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LT_ABBR
*&      --> P_
*&---------------------------------------------------------------------*
form BUILD_HEADER_FROM_HEADER  tables   P_LT_ABBR structure ZFI_RPT_GL_ABBR
                         using    P_ABBR.

  append value ST_FINAL( ABBR = P_ABBR
                         ABBR_TEXT = P_LT_ABBR[ ABBR = P_ABBR ]-ABBR_TEXT
                         JAN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_H where ( ABBR = P_ABBR ) next X = X + LF-JAN )
                         FEB = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_H where ( ABBR = P_ABBR ) next X = X + LF-FEB )
                         MAR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_H where ( ABBR = P_ABBR ) next X = X + LF-MAR )
                         APR = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_H where ( ABBR = P_ABBR ) next X = X + LF-APR )
                         MAY = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_H where ( ABBR = P_ABBR ) next X = X + LF-MAY )
                         JUN = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_H where ( ABBR = P_ABBR ) next X = X + LF-JUN )
                         JUL = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_H where ( ABBR = P_ABBR ) next X = X + LF-JUL )
                         AUG = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_H where ( ABBR = P_ABBR ) next X = X + LF-AUG )
                         SEP = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_H where ( ABBR = P_ABBR ) next X = X + LF-SEP )
                         OCT = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_H where ( ABBR = P_ABBR ) next X = X + LF-OCT )
                         NOV = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_H where ( ABBR = P_ABBR ) next X = X + LF-NOV )
                         DEC = reduce FINS_VHCUR12( init X   type FINS_VHCUR12 for LF in IT_FINAL_H where ( ABBR = P_ABBR ) next X = X + LF-DEC )
                       ) to IT_FINAL_H.
endform.
*&---------------------------------------------------------------------*
*& Form build_pnl_dynamic
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LT_ABBR
*&      --> LT_RPT_LAYO
*&      --> LT_ABBR_CALC
*&---------------------------------------------------------------------*
form BUILD_PNL_DYNAMIC  tables   LT_ABBR structure ZFI_RPT_GL_ABBR
                                 LT_RPT_LAYO structure ZFI_RPT_LAYO
                                 LT_ABBR_CALC structure ZFI_ABBR_CALC.

  data: JAN  type FINS_VHCUR12,
        FEB  type FINS_VHCUR12,
        MAR  type FINS_VHCUR12,
        APR  type FINS_VHCUR12,
        MAY  type FINS_VHCUR12,
        JUN  type FINS_VHCUR12,
        JUL  type FINS_VHCUR12,
        AUG  type FINS_VHCUR12,
        SEP  type FINS_VHCUR12,
        OCT  type FINS_VHCUR12,
        NOV  type FINS_VHCUR12,
        DEC  type FINS_VHCUR12,
        YTD  type FINS_VHCUR12,

        JANC type FINS_VHCUR12,
        FEBC type FINS_VHCUR12,
        MARC type FINS_VHCUR12,
        APRC type FINS_VHCUR12,
        MAYC type FINS_VHCUR12,
        JUNC type FINS_VHCUR12,
        JULC type FINS_VHCUR12,
        AUGC type FINS_VHCUR12,
        SEPC type FINS_VHCUR12,
        OCTC type FINS_VHCUR12,
        NOVC type FINS_VHCUR12,
        DECC type FINS_VHCUR12
        .

  loop at LT_RPT_LAYO into data(LS_RLAYO).
    clear: JAN, FEB, MAR, APR, MAY, JUN, JUL, AUG, SEP, OCT, NOV, DEC,
           JANC, FEBC, MARC, APRC, MAYC, JUNC, JULC, AUGC, SEPC, OCTC, NOVC, DECC.

    loop at LT_ABBR_CALC into data(LS_CALC) where ABBR = LS_RLAYO-ABBR.
      read table IT_FINAL_H into data(LS_H) with key ABBR = LS_CALC-SOURCE_ABBR.
      if SY-SUBRC = 0.
        case LS_CALC-OPERATOR.
          when '+'.
            JAN = JAN + LS_H-JAN.
            FEB = FEB + LS_H-FEB.
            MAR = MAR + LS_H-MAR.
            APR = APR + LS_H-APR.
            MAY = MAY + LS_H-MAY.
            JUN = JUN + LS_H-JUN.
            JUL = JUL + LS_H-JUL.
            AUG = AUG + LS_H-AUG.
            SEP = SEP + LS_H-SEP.
            OCT = OCT + LS_H-OCT.
            NOV = NOV + LS_H-NOV.
            DEC = DEC + LS_H-DEC.

            JANC = JANC + LS_H-JANC.
            FEBC = FEBC + LS_H-FEBC.
            MARC = MARC + LS_H-MARC.
            APRC = APRC + LS_H-APRC.
            MAYC = MAYC + LS_H-MAYC.
            JUNC = JUNC + LS_H-JUNC.
            JULC = JULC + LS_H-JULC.
            AUGC = AUGC + LS_H-AUGC.
            SEPC = SEPC + LS_H-SEPC.
            OCTC = OCTC + LS_H-OCTC.
            NOVC = NOVC + LS_H-NOVC.
            DECC = DECC + LS_H-DECC.

          when '-'.
            JAN = JAN - LS_H-JAN.
            FEB = FEB - LS_H-FEB.
            MAR = MAR - LS_H-MAR.
            APR = APR - LS_H-APR.
            MAY = MAY - LS_H-MAY.
            JUN = JUN - LS_H-JUN.
            JUL = JUL - LS_H-JUL.
            AUG = AUG - LS_H-AUG.
            SEP = SEP - LS_H-SEP.
            OCT = OCT - LS_H-OCT.
            NOV = NOV - LS_H-NOV.
            DEC = DEC - LS_H-DEC.

            JANC = JANC - LS_H-JANC.
            FEBC = FEBC - LS_H-FEBC.
            MARC = MARC - LS_H-MARC.
            APRC = APRC - LS_H-APRC.
            MAYC = MAYC - LS_H-MAYC.
            JUNC = JUNC - LS_H-JUNC.
            JULC = JULC - LS_H-JULC.
            AUGC = AUGC - LS_H-AUGC.
            SEPC = SEPC - LS_H-SEPC.
            OCTC = OCTC - LS_H-OCTC.
            NOVC = NOVC - LS_H-NOVC.
            DECC = DECC - LS_H-DECC.

          when '/'.
            try.
                JAN = ( JAN / LS_H-JAN ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                FEB = ( FEB / LS_H-FEB ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                MAR = ( MAR / LS_H-MAR ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                APR = ( APR / LS_H-APR ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                MAY = ( MAY / LS_H-MAY ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                JUN = ( JUN / LS_H-JUN ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                JUL = ( JUL / LS_H-JUL ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                AUG = ( AUG / LS_H-AUG ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                SEP = ( SEP / LS_H-SEP ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                OCT = ( OCT / LS_H-OCT ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                NOV = ( NOV / LS_H-NOV ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                DEC = ( DEC / LS_H-DEC ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                JANC = ( JANC / LS_H-JANC ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                FEBC = ( FEBC / LS_H-FEBC ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                MARC = ( MARC / LS_H-MARC ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                APRC = ( APRC / LS_H-APRC ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                MAYC = ( MAYC / LS_H-MAYC ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                JUNC = ( JUNC / LS_H-JUNC ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                JULC = ( JULC / LS_H-JULC ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                AUGC = ( AUGC / LS_H-AUGC ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                SEPC = ( SEPC / LS_H-SEPC ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                OCTC = ( OCTC / LS_H-OCTC ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                NOVC = ( NOVC / LS_H-NOVC ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

            try.
                DECC = ( DECC / LS_H-DECC ) * 100.
              catch CX_SY_ZERODIVIDE.
            endtry.

        endcase.
      else.
        data(HEADER_SUBTOTAL) = 'X'.
      endif.
    endloop.
    if SY-SUBRC <> 0.
      perform BUILD_HEADER_TABLE tables LT_ABBR using LS_RLAYO-ABBR.
    else.
      append value ST_FINAL( ABBR = LS_RLAYO-ABBR
                             ABBR_TEXT = LS_RLAYO-ABBR_TEXT
                             JAN = JAN
                             FEB = FEB
                             MAR = MAR
                             APR = APR
                             MAY = MAY
                             JUN = JUN
                             JUL = JUL
                             AUG = AUG
                             SEP = SEP
                             OCT = OCT
                             NOV = NOV
                             DEC = DEC

                             JANC = JANC
                             FEBC = FEBC
                             MARC = MARC
                             APRC = APRC
                             MAYC = MAYC
                             JUNC = JUNC
                             JULC = JULC
                             AUGC = AUGC
                             SEPC = SEPC
                             OCTC = OCTC
                             NOVC = NOVC
                             DECC = DECC

                             HEADER_SUBTOTAL = HEADER_SUBTOTAL
                           ) to IT_FINAL_H.
    endif.

  endloop.

  ""--- loop again to sum values for subtotal in header lines
  loop at IT_FINAL_H assigning field-symbol(<FS_H>) where HEADER_SUBTOTAL eq 'X'.
    clear: JAN, FEB, MAR, APR, MAY, JUN, JUL, AUG, SEP, OCT, NOV, DEC,
           JANC, FEBC, MARC, APRC, MAYC, JUNC, JULC, AUGC, SEPC, OCTC, NOVC,DECC.

    loop at LT_ABBR_CALC into LS_CALC where ABBR = <FS_H>-ABBR.
      read table IT_FINAL_H into LS_H with key ABBR = LS_CALC-SOURCE_ABBR.
      if SY-SUBRC = 0.
        case LS_CALC-OPERATOR.
          when '+'.
            JAN = JAN + LS_H-JAN.
            FEB = FEB + LS_H-FEB.
            MAR = MAR + LS_H-MAR.
            APR = APR + LS_H-APR.
            MAY = MAY + LS_H-MAY.
            JUN = JUN + LS_H-JUN.
            JUL = JUL + LS_H-JUL.
            AUG = AUG + LS_H-AUG.
            SEP = SEP + LS_H-SEP.
            OCT = OCT + LS_H-OCT.
            NOV = NOV + LS_H-NOV.
            DEC = DEC + LS_H-DEC.

            JANC = JANC + LS_H-JANC.
            FEBC = FEBC + LS_H-FEBC.
            MARC = MARC + LS_H-MARC.
            APRC = APRC + LS_H-APRC.
            MAYC = MAYC + LS_H-MAYC.
            JUNC = JUNC + LS_H-JUNC.
            JULC = JULC + LS_H-JULC.
            AUGC = AUGC + LS_H-AUGC.
            SEPC = SEPC + LS_H-SEPC.
            OCTC = OCTC + LS_H-OCTC.
            NOVC = NOVC + LS_H-NOVC.
            DECC = DECC + LS_H-DECC.

          when '-'.
            JAN = JAN - LS_H-JAN.
            FEB = FEB - LS_H-FEB.
            MAR = MAR - LS_H-MAR.
            APR = APR - LS_H-APR.
            MAY = MAY - LS_H-MAY.
            JUN = JUN - LS_H-JUN.
            JUL = JUL - LS_H-JUL.
            AUG = AUG - LS_H-AUG.
            SEP = SEP - LS_H-SEP.
            OCT = OCT - LS_H-OCT.
            NOV = NOV - LS_H-NOV.
            DEC = DEC - LS_H-DEC.

            JANC = JANC - LS_H-JANC.
            FEBC = FEBC - LS_H-FEBC.
            MARC = MARC - LS_H-MARC.
            APRC = APRC - LS_H-APRC.
            MAYC = MAYC - LS_H-MAYC.
            JUNC = JUNC - LS_H-JUNC.
            JULC = JULC - LS_H-JULC.
            AUGC = AUGC - LS_H-AUGC.
            SEPC = SEPC - LS_H-SEPC.
            OCTC = OCTC - LS_H-OCTC.
            NOVC = NOVC - LS_H-NOVC.
            DECC = DECC - LS_H-DECC.
        endcase.
      endif.
    endloop.

    <FS_H>-JAN = JAN.
    <FS_H>-FEB = FEB.
    <FS_H>-MAR = MAR.
    <FS_H>-APR = APR.
    <FS_H>-MAY = MAY.
    <FS_H>-JUN = JUN.
    <FS_H>-JUL = JUL.
    <FS_H>-AUG = AUG.
    <FS_H>-SEP = SEP.
    <FS_H>-OCT = OCT.
    <FS_H>-NOV = NOV.
    <FS_H>-DEC = DEC.

    <FS_H>-JANC = JANC.
    <FS_H>-FEBC = FEBC.
    <FS_H>-MARC = MARC.
    <FS_H>-APRC = APRC.
    <FS_H>-MAYC = MAYC.
    <FS_H>-JUNC = JUNC.
    <FS_H>-JULC = JULC.
    <FS_H>-AUGC = AUGC.
    <FS_H>-SEPC = SEPC.
    <FS_H>-OCTC = OCTC.
    <FS_H>-NOVC = NOVC.
    <FS_H>-DECC = DECC.
  endloop.

endform.
*&---------------------------------------------------------------------*
*& Form build_bal_dynamic
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LT_ABBR
*&      --> LT_RPT_LAYO
*&      --> LT_ABBR_CALC
*&---------------------------------------------------------------------*
form BUILD_BAL_DYNAMIC  tables   LT_ABBR structure ZFI_RPT_GL_ABBR
                                 LT_RPT_LAYO structure ZFI_RPT_LAYO
                                 LT_ABBR_CALC structure ZFI_ABBR_CALC.

  data: JAN  type FINS_VHCUR12,
        FEB  type FINS_VHCUR12,
        MAR  type FINS_VHCUR12,
        APR  type FINS_VHCUR12,
        MAY  type FINS_VHCUR12,
        JUN  type FINS_VHCUR12,
        JUL  type FINS_VHCUR12,
        AUG  type FINS_VHCUR12,
        SEP  type FINS_VHCUR12,
        OCT  type FINS_VHCUR12,
        NOV  type FINS_VHCUR12,
        DEC  type FINS_VHCUR12,
        YTD  type FINS_VHCUR12,

        JANC type FINS_VHCUR12,
        FEBC type FINS_VHCUR12,
        MARC type FINS_VHCUR12,
        APRC type FINS_VHCUR12,
        MAYC type FINS_VHCUR12,
        JUNC type FINS_VHCUR12,
        JULC type FINS_VHCUR12,
        AUGC type FINS_VHCUR12,
        SEPC type FINS_VHCUR12,
        OCTC type FINS_VHCUR12,
        NOVC type FINS_VHCUR12,
        DECC type FINS_VHCUR12
        .

  loop at LT_RPT_LAYO into data(LS_RLAYO).
    clear: JAN, FEB, MAR, APR, MAY, JUN, JUL, AUG, SEP, OCT, NOV, DEC,
           JANC, FEBC, MARC, APRC, MAYC, JUNC, JULC, AUGC, SEPC, OCTC, NOVC,DECC.

    loop at LT_ABBR_CALC into data(LS_CALC) where ABBR = LS_RLAYO-ABBR.
      read table IT_FINAL_H into data(LS_H) with key ABBR = LS_CALC-SOURCE_ABBR.
      if SY-SUBRC = 0.
        case LS_CALC-OPERATOR.
          when '+'.
            JAN = JAN + LS_H-JAN.
            FEB = FEB + LS_H-FEB.
            MAR = MAR + LS_H-MAR.
            APR = APR + LS_H-APR.
            MAY = MAY + LS_H-MAY.
            JUN = JUN + LS_H-JUN.
            JUL = JUL + LS_H-JUL.
            AUG = AUG + LS_H-AUG.
            SEP = SEP + LS_H-SEP.
            OCT = OCT + LS_H-OCT.
            NOV = NOV + LS_H-NOV.
            DEC = DEC + LS_H-DEC.

            JANC = JANC + LS_H-JANC.
            FEBC = FEBC + LS_H-FEBC.
            MARC = MARC + LS_H-MARC.
            APRC = APRC + LS_H-APRC.
            MAYC = MAYC + LS_H-MAYC.
            JUNC = JUNC + LS_H-JUNC.
            JULC = JULC + LS_H-JULC.
            AUGC = AUGC + LS_H-AUGC.
            SEPC = SEPC + LS_H-SEPC.
            OCTC = OCTC + LS_H-OCTC.
            NOVC = NOVC + LS_H-NOVC.
            DECC = DECC + LS_H-DECC.

          when '-'.
            JAN = JAN - LS_H-JAN.
            FEB = FEB - LS_H-FEB.
            MAR = MAR - LS_H-MAR.
            APR = APR - LS_H-APR.
            MAY = MAY - LS_H-MAY.
            JUN = JUN - LS_H-JUN.
            JUL = JUL - LS_H-JUL.
            AUG = AUG - LS_H-AUG.
            SEP = SEP - LS_H-SEP.
            OCT = OCT - LS_H-OCT.
            NOV = NOV - LS_H-NOV.
            DEC = DEC - LS_H-DEC.

            JANC = JANC - LS_H-JANC.
            FEBC = FEBC - LS_H-FEBC.
            MARC = MARC - LS_H-MARC.
            APRC = APRC - LS_H-APRC.
            MAYC = MAYC - LS_H-MAYC.
            JUNC = JUNC - LS_H-JUNC.
            JULC = JULC - LS_H-JULC.
            AUGC = AUGC - LS_H-AUGC.
            SEPC = SEPC - LS_H-SEPC.
            OCTC = OCTC - LS_H-OCTC.
            NOVC = NOVC - LS_H-NOVC.
            DECC = DECC - LS_H-DECC.
        endcase.
      else.
        data(HEADER_SUBTOTAL) = 'X'.
      endif.
    endloop.
    if SY-SUBRC <> 0.
      perform BUILD_HEADER_TABLE tables LT_ABBR using LS_RLAYO-ABBR.
    else.
      append value ST_FINAL( ABBR = LS_RLAYO-ABBR
                             ABBR_TEXT = LS_RLAYO-ABBR_TEXT
                             JAN = JAN
                             FEB = FEB
                             MAR = MAR
                             APR = APR
                             MAY = MAY
                             JUN = JUN
                             JUL = JUL
                             AUG = AUG
                             SEP = SEP
                             OCT = OCT
                             NOV = NOV
                             DEC = DEC

                             JANC = JANC
                             FEBC = FEBC
                             MARC = MARC
                             APRC = APRC
                             MAYC = MAYC
                             JUNC = JUNC
                             JULC = JULC
                             AUGC = AUGC
                             SEPC = SEPC
                             OCTC = OCTC
                             NOVC = NOVC
                             DECC = DECC

                             HEADER_SUBTOTAL = HEADER_SUBTOTAL
                           ) to IT_FINAL_H.
    endif.

    clear: HEADER_SUBTOTAL.

  endloop.

  ""--- loop again to sum values for subtotal in header lines
  loop at IT_FINAL_H assigning field-symbol(<FS_H>) where HEADER_SUBTOTAL eq 'X'.
    clear: JAN, FEB, MAR, APR, MAY, JUN, JUL, AUG, SEP, OCT, NOV, DEC,
           JANC, FEBC, MARC, APRC, MAYC, JUNC, JULC, AUGC, SEPC, OCTC, NOVC,DECC.

    loop at LT_ABBR_CALC into LS_CALC where ABBR = <FS_H>-ABBR.
      read table IT_FINAL_H into LS_H with key ABBR = LS_CALC-SOURCE_ABBR.
      if SY-SUBRC = 0.
        case LS_CALC-OPERATOR.
          when '+'.
            JAN = JAN + LS_H-JAN.
            FEB = FEB + LS_H-FEB.
            MAR = MAR + LS_H-MAR.
            APR = APR + LS_H-APR.
            MAY = MAY + LS_H-MAY.
            JUN = JUN + LS_H-JUN.
            JUL = JUL + LS_H-JUL.
            AUG = AUG + LS_H-AUG.
            SEP = SEP + LS_H-SEP.
            OCT = OCT + LS_H-OCT.
            NOV = NOV + LS_H-NOV.
            DEC = DEC + LS_H-DEC.

            JANC = JANC + LS_H-JANC.
            FEBC = FEBC + LS_H-FEBC.
            MARC = MARC + LS_H-MARC.
            APRC = APRC + LS_H-APRC.
            MAYC = MAYC + LS_H-MAYC.
            JUNC = JUNC + LS_H-JUNC.
            JULC = JULC + LS_H-JULC.
            AUGC = AUGC + LS_H-AUGC.
            SEPC = SEPC + LS_H-SEPC.
            OCTC = OCTC + LS_H-OCTC.
            NOVC = NOVC + LS_H-NOVC.
            DECC = DECC + LS_H-DECC.

          when '-'.
            JAN = JAN - LS_H-JAN.
            FEB = FEB - LS_H-FEB.
            MAR = MAR - LS_H-MAR.
            APR = APR - LS_H-APR.
            MAY = MAY - LS_H-MAY.
            JUN = JUN - LS_H-JUN.
            JUL = JUL - LS_H-JUL.
            AUG = AUG - LS_H-AUG.
            SEP = SEP - LS_H-SEP.
            OCT = OCT - LS_H-OCT.
            NOV = NOV - LS_H-NOV.
            DEC = DEC - LS_H-DEC.

            JANC = JANC - LS_H-JANC.
            FEBC = FEBC - LS_H-FEBC.
            MARC = MARC - LS_H-MARC.
            APRC = APRC - LS_H-APRC.
            MAYC = MAYC - LS_H-MAYC.
            JUNC = JUNC - LS_H-JUNC.
            JULC = JULC - LS_H-JULC.
            AUGC = AUGC - LS_H-AUGC.
            SEPC = SEPC - LS_H-SEPC.
            OCTC = OCTC - LS_H-OCTC.
            NOVC = NOVC - LS_H-NOVC.
            DECC = DECC - LS_H-DECC.
        endcase.
      endif.
    endloop.

    <FS_H>-JAN = JAN.
    <FS_H>-FEB = FEB.
    <FS_H>-MAR = MAR.
    <FS_H>-APR = APR.
    <FS_H>-MAY = MAY.
    <FS_H>-JUN = JUN.
    <FS_H>-JUL = JUL.
    <FS_H>-AUG = AUG.
    <FS_H>-SEP = SEP.
    <FS_H>-OCT = OCT.
    <FS_H>-NOV = NOV.
    <FS_H>-DEC = DEC.

    <FS_H>-JANC = JANC.
    <FS_H>-FEBC = FEBC.
    <FS_H>-MARC = MARC.
    <FS_H>-APRC = APRC.
    <FS_H>-MAYC = MAYC.
    <FS_H>-JUNC = JUNC.
    <FS_H>-JULC = JULC.
    <FS_H>-AUGC = AUGC.
    <FS_H>-SEPC = SEPC.
    <FS_H>-OCTC = OCTC.
    <FS_H>-NOVC = NOVC.
    <FS_H>-DECC = DECC.
  endloop.

endform.
*&---------------------------------------------------------------------*
*& Form build_bal_period_sum
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
form BUILD_BAL_PERIOD_SUM .

  loop at IT_FINAL_I assigning field-symbol(<FS_I>).

    <FS_I>-JAN = <FS_I>-JAN + <fs_i>-BAL_CARRY_FWD.
    <FS_I>-FEB = <FS_I>-FEB + <FS_I>-JAN.
    <FS_I>-MAR = <FS_I>-MAR + <FS_I>-FEB.
    <FS_I>-APR = <FS_I>-APR + <FS_I>-MAR.
    <FS_I>-MAY = <FS_I>-MAY + <FS_I>-APR.
    <FS_I>-JUN = <FS_I>-JUN + <FS_I>-MAY.
    <FS_I>-JUL = <FS_I>-JUL + <FS_I>-JUN.
    <FS_I>-AUG = <FS_I>-AUG + <FS_I>-JUL.
    <FS_I>-SEP = <FS_I>-SEP + <FS_I>-AUG.
    <FS_I>-OCT = <FS_I>-OCT + <FS_I>-SEP.
    <FS_I>-NOV = <FS_I>-NOV + <FS_I>-OCT.
    <FS_I>-DEC = <FS_I>-DEC + <FS_I>-NOV.

    <FS_I>-JANC = <FS_I>-JANC + <fs_i>-BAL_CARRY_FWD_C.
    <FS_I>-FEBC = <FS_I>-FEBC + <FS_I>-JANC.
    <FS_I>-MARC = <FS_I>-MARC + <FS_I>-FEBC.
    <FS_I>-APRC = <FS_I>-APRC + <FS_I>-MARC.
    <FS_I>-MAYC = <FS_I>-MAYC + <FS_I>-APRC.
    <FS_I>-JUNC = <FS_I>-JUNC + <FS_I>-MAYC.
    <FS_I>-JULC = <FS_I>-JULC + <FS_I>-JUNC.
    <FS_I>-AUGC = <FS_I>-AUGC + <FS_I>-JULC.
    <FS_I>-SEPC = <FS_I>-SEPC + <FS_I>-AUGC.
    <FS_I>-OCTC = <FS_I>-OCTC + <FS_I>-SEPC.
    <FS_I>-NOVC = <FS_I>-NOVC + <FS_I>-OCTC.
    <FS_I>-DECC = <FS_I>-DECC + <FS_I>-NOVC.

  endloop.

  loop at IT_FINAL_PC assigning field-symbol(<FS_PC>).

    <FS_PC>-JAN = <FS_PC>-JAN + <fs_pc>-BAL_CARRY_FWD.
    <FS_PC>-FEB = <FS_PC>-FEB + <FS_PC>-JAN.
    <FS_PC>-MAR = <FS_PC>-MAR + <FS_PC>-FEB.
    <FS_PC>-APR = <FS_PC>-APR + <FS_PC>-MAR.
    <FS_PC>-MAY = <FS_PC>-MAY + <FS_PC>-APR.
    <FS_PC>-JUN = <FS_PC>-JUN + <FS_PC>-MAY.
    <FS_PC>-JUL = <FS_PC>-JUL + <FS_PC>-JUN.
    <FS_PC>-AUG = <FS_PC>-AUG + <FS_PC>-JUL.
    <FS_PC>-SEP = <FS_PC>-SEP + <FS_PC>-AUG.
    <FS_PC>-OCT = <FS_PC>-OCT + <FS_PC>-SEP.
    <FS_PC>-NOV = <FS_PC>-NOV + <FS_PC>-OCT.
    <FS_PC>-DEC = <FS_PC>-DEC + <FS_PC>-NOV.

    <FS_PC>-JANC = <FS_PC>-JANC + + <fs_pc>-BAL_CARRY_FWD_C.
    <FS_PC>-FEBC = <FS_PC>-FEBC + <FS_PC>-JANC.
    <FS_PC>-MARC = <FS_PC>-MARC + <FS_PC>-FEBC.
    <FS_PC>-APRC = <FS_PC>-APRC + <FS_PC>-MARC.
    <FS_PC>-MAYC = <FS_PC>-MAYC + <FS_PC>-APRC.
    <FS_PC>-JUNC = <FS_PC>-JUNC + <FS_PC>-MAYC.
    <FS_PC>-JULC = <FS_PC>-JULC + <FS_PC>-JUNC.
    <FS_PC>-AUGC = <FS_PC>-AUGC + <FS_PC>-JULC.
    <FS_PC>-SEPC = <FS_PC>-SEPC + <FS_PC>-AUGC.
    <FS_PC>-OCTC = <FS_PC>-OCTC + <FS_PC>-SEPC.
    <FS_PC>-NOVC = <FS_PC>-NOVC + <FS_PC>-OCTC.
    <FS_PC>-DECC = <FS_PC>-DECC + <FS_PC>-NOVC.

  endloop.

endform.
*&---------------------------------------------------------------------*
*& Form build_amount_in_thousand
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
form BUILD_AMOUNT_IN_THOUSAND .

  loop at IT_FINAL_H assigning field-symbol(<FS_H>).

    <FS_H>-JAN = <FS_H>-JAN / 1000.
    <FS_H>-FEB = <FS_H>-FEB / 1000.
    <FS_H>-MAR = <FS_H>-MAR / 1000.
    <FS_H>-APR = <FS_H>-APR / 1000.
    <FS_H>-MAY = <FS_H>-MAY / 1000.
    <FS_H>-JUN = <FS_H>-JUN / 1000.
    <FS_H>-JUL = <FS_H>-JUL / 1000.
    <FS_H>-AUG = <FS_H>-AUG / 1000.
    <FS_H>-SEP = <FS_H>-SEP / 1000.
    <FS_H>-OCT = <FS_H>-OCT / 1000.
    <FS_H>-NOV = <FS_H>-NOV / 1000.
    <FS_H>-DEC = <FS_H>-DEC / 1000.
    <FS_H>-ACTUALS_YTD = <FS_H>-ACTUALS_YTD / 1000.

    <FS_H>-JANC = <FS_H>-JANC / 1000.
    <FS_H>-FEBC = <FS_H>-FEBC / 1000.
    <FS_H>-MARC = <FS_H>-MARC / 1000.
    <FS_H>-APRC = <FS_H>-APRC / 1000.
    <FS_H>-MAYC = <FS_H>-MAYC / 1000.
    <FS_H>-JUNC = <FS_H>-JUNC / 1000.
    <FS_H>-JULC = <FS_H>-JULC / 1000.
    <FS_H>-AUGC = <FS_H>-AUGC / 1000.
    <FS_H>-SEPC = <FS_H>-SEPC / 1000.
    <FS_H>-OCTC = <FS_H>-OCTC / 1000.
    <FS_H>-NOVC = <FS_H>-NOVC / 1000.
    <FS_H>-DECC = <FS_H>-DECC / 1000.
    <FS_H>-ACTUALS_YTDC = <FS_H>-ACTUALS_YTDC / 1000.

  endloop.

  loop at IT_FINAL_I assigning field-symbol(<FS_I>).

    <FS_I>-JAN = <FS_I>-JAN / 1000.
    <FS_I>-FEB = <FS_I>-FEB / 1000.
    <FS_I>-MAR = <FS_I>-MAR / 1000.
    <FS_I>-APR = <FS_I>-APR / 1000.
    <FS_I>-MAY = <FS_I>-MAY / 1000.
    <FS_I>-JUN = <FS_I>-JUN / 1000.
    <FS_I>-JUL = <FS_I>-JUL / 1000.
    <FS_I>-AUG = <FS_I>-AUG / 1000.
    <FS_I>-SEP = <FS_I>-SEP / 1000.
    <FS_I>-OCT = <FS_I>-OCT / 1000.
    <FS_I>-NOV = <FS_I>-NOV / 1000.
    <FS_I>-DEC = <FS_I>-DEC / 1000.
    <FS_I>-ACTUALS_YTD = <FS_I>-ACTUALS_YTD / 1000.

    <FS_I>-JANC = <FS_I>-JANC / 1000.
    <FS_I>-FEBC = <FS_I>-FEBC / 1000.
    <FS_I>-MARC = <FS_I>-MARC / 1000.
    <FS_I>-APRC = <FS_I>-APRC / 1000.
    <FS_I>-MAYC = <FS_I>-MAYC / 1000.
    <FS_I>-JUNC = <FS_I>-JUNC / 1000.
    <FS_I>-JULC = <FS_I>-JULC / 1000.
    <FS_I>-AUGC = <FS_I>-AUGC / 1000.
    <FS_I>-SEPC = <FS_I>-SEPC / 1000.
    <FS_I>-OCTC = <FS_I>-OCTC / 1000.
    <FS_I>-NOVC = <FS_I>-NOVC / 1000.
    <FS_I>-DECC = <FS_I>-DECC / 1000.
    <FS_I>-ACTUALS_YTDC = <FS_I>-ACTUALS_YTDC / 1000.

  endloop.

  loop at IT_FINAL_CP assigning <FS_I>.
    <FS_I>-JAN = <FS_I>-JAN / 1000.
    <FS_I>-FEB = <FS_I>-FEB / 1000.
    <FS_I>-MAR = <FS_I>-MAR / 1000.
    <FS_I>-APR = <FS_I>-APR / 1000.
    <FS_I>-MAY = <FS_I>-MAY / 1000.
    <FS_I>-JUN = <FS_I>-JUN / 1000.
    <FS_I>-JUL = <FS_I>-JUL / 1000.
    <FS_I>-AUG = <FS_I>-AUG / 1000.
    <FS_I>-SEP = <FS_I>-SEP / 1000.
    <FS_I>-OCT = <FS_I>-OCT / 1000.
    <FS_I>-NOV = <FS_I>-NOV / 1000.
    <FS_I>-DEC = <FS_I>-DEC / 1000.
    <FS_I>-ACTUALS_YTD = <FS_I>-ACTUALS_YTD / 1000.

    <FS_I>-JANC = <FS_I>-JANC / 1000.
    <FS_I>-FEBC = <FS_I>-FEBC / 1000.
    <FS_I>-MARC = <FS_I>-MARC / 1000.
    <FS_I>-APRC = <FS_I>-APRC / 1000.
    <FS_I>-MAYC = <FS_I>-MAYC / 1000.
    <FS_I>-JUNC = <FS_I>-JUNC / 1000.
    <FS_I>-JULC = <FS_I>-JULC / 1000.
    <FS_I>-AUGC = <FS_I>-AUGC / 1000.
    <FS_I>-SEPC = <FS_I>-SEPC / 1000.
    <FS_I>-OCTC = <FS_I>-OCTC / 1000.
    <FS_I>-NOVC = <FS_I>-NOVC / 1000.
    <FS_I>-DECC = <FS_I>-DECC / 1000.
    <FS_I>-ACTUALS_YTDC = <FS_I>-ACTUALS_YTDC / 1000.
  endloop.

  loop at IT_FINAL_CC assigning <FS_I>.
    <FS_I>-JAN = <FS_I>-JAN / 1000.
    <FS_I>-FEB = <FS_I>-FEB / 1000.
    <FS_I>-MAR = <FS_I>-MAR / 1000.
    <FS_I>-APR = <FS_I>-APR / 1000.
    <FS_I>-MAY = <FS_I>-MAY / 1000.
    <FS_I>-JUN = <FS_I>-JUN / 1000.
    <FS_I>-JUL = <FS_I>-JUL / 1000.
    <FS_I>-AUG = <FS_I>-AUG / 1000.
    <FS_I>-SEP = <FS_I>-SEP / 1000.
    <FS_I>-OCT = <FS_I>-OCT / 1000.
    <FS_I>-NOV = <FS_I>-NOV / 1000.
    <FS_I>-DEC = <FS_I>-DEC / 1000.
    <FS_I>-ACTUALS_YTD = <FS_I>-ACTUALS_YTD / 1000.

    <FS_I>-JANC = <FS_I>-JANC / 1000.
    <FS_I>-FEBC = <FS_I>-FEBC / 1000.
    <FS_I>-MARC = <FS_I>-MARC / 1000.
    <FS_I>-APRC = <FS_I>-APRC / 1000.
    <FS_I>-MAYC = <FS_I>-MAYC / 1000.
    <FS_I>-JUNC = <FS_I>-JUNC / 1000.
    <FS_I>-JULC = <FS_I>-JULC / 1000.
    <FS_I>-AUGC = <FS_I>-AUGC / 1000.
    <FS_I>-SEPC = <FS_I>-SEPC / 1000.
    <FS_I>-OCTC = <FS_I>-OCTC / 1000.
    <FS_I>-NOVC = <FS_I>-NOVC / 1000.
    <FS_I>-DECC = <FS_I>-DECC / 1000.
    <FS_I>-ACTUALS_YTDC = <FS_I>-ACTUALS_YTDC / 1000.
  endloop.

  loop at IT_FINAL_PC assigning <FS_I>.
    <FS_I>-JAN = <FS_I>-JAN / 1000.
    <FS_I>-FEB = <FS_I>-FEB / 1000.
    <FS_I>-MAR = <FS_I>-MAR / 1000.
    <FS_I>-APR = <FS_I>-APR / 1000.
    <FS_I>-MAY = <FS_I>-MAY / 1000.
    <FS_I>-JUN = <FS_I>-JUN / 1000.
    <FS_I>-JUL = <FS_I>-JUL / 1000.
    <FS_I>-AUG = <FS_I>-AUG / 1000.
    <FS_I>-SEP = <FS_I>-SEP / 1000.
    <FS_I>-OCT = <FS_I>-OCT / 1000.
    <FS_I>-NOV = <FS_I>-NOV / 1000.
    <FS_I>-DEC = <FS_I>-DEC / 1000.
    <FS_I>-ACTUALS_YTD = <FS_I>-ACTUALS_YTD / 1000.

    <FS_I>-JANC = <FS_I>-JANC / 1000.
    <FS_I>-FEBC = <FS_I>-FEBC / 1000.
    <FS_I>-MARC = <FS_I>-MARC / 1000.
    <FS_I>-APRC = <FS_I>-APRC / 1000.
    <FS_I>-MAYC = <FS_I>-MAYC / 1000.
    <FS_I>-JUNC = <FS_I>-JUNC / 1000.
    <FS_I>-JULC = <FS_I>-JULC / 1000.
    <FS_I>-AUGC = <FS_I>-AUGC / 1000.
    <FS_I>-SEPC = <FS_I>-SEPC / 1000.
    <FS_I>-OCTC = <FS_I>-OCTC / 1000.
    <FS_I>-NOVC = <FS_I>-NOVC / 1000.
    <FS_I>-DECC = <FS_I>-DECC / 1000.
    <FS_I>-ACTUALS_YTDC = <FS_I>-ACTUALS_YTDC / 1000.
  endloop.

endform.
*&---------------------------------------------------------------------*
*& Form disp_data_pc
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
form DISP_DATA_PC .

  data: LO_TREE         type ref to CL_SALV_TREE,
*        LO_NODES type ref to CL_SALV_NODES,
        DY_TABLE_ABBR   type ref to DATA,
        DY_TABLE_ABBR_C type ref to DATA,
        DY_TABLE_GL     type ref to DATA,
        DY_TABLE_GL_C   type ref to DATA,
        DY_TABLE        type ref to DATA,
        DY_LINE_ABBR    type ref to DATA,
        DY_LINE_ABBR_C  type ref to DATA,
        DY_LINE         type ref to DATA,
        DY_LINE_C       type ref to DATA.

  case 'X'.
    when R_PNL.
      data(L_RPT_TYPE) = 'PNL'.
    when R_BAL.
      L_RPT_TYPE = 'BAL'.
    when R_CFL.
      L_RPT_TYPE = 'CFL'.
  endcase.

  select * from ZFI_RPT_GL_ABBR where RPT_TYPE = @L_RPT_TYPE into table @data(LT_ABBR).
  if SY-SUBRC = 0.
    select * from ZFI_RPT_LAYO where RPT_TYPE = @L_RPT_TYPE order by LAYOUT_LEVEL ascending into table @data(LT_RPT_LAYO).

    select * from ZFI_ABBR_CALC for all entries in @LT_RPT_LAYO where ABBR = @LT_RPT_LAYO-ABBR order by primary key into table @data(LT_ABBR_CALC).
  endif.

  data(LT_TEMP_PC) = IT_FINAL_PC[].
  sort LT_TEMP_PC by PRCTR.
  delete adjacent duplicates from LT_TEMP_PC comparing PRCTR.

  data(LT_COMPONENTS_GL) = value CL_ABAP_STRUCTDESCR=>COMPONENT_TABLE( ).
  data(LT_COMPONENTS_ABBR) = value CL_ABAP_STRUCTDESCR=>COMPONENT_TABLE( ).

  append value #( NAME = 'ABBR'      TYPE = cast #( CL_ABAP_DATADESCR=>DESCRIBE_BY_NAME( 'ZDE_ABBR' ) ) ) to LT_COMPONENTS_GL.
  append value #( NAME = 'ABBR_TEXT' TYPE = cast #( CL_ABAP_DATADESCR=>DESCRIBE_BY_NAME( 'ZDE_ABBR_TEXT' ) ) ) to LT_COMPONENTS_GL.
  append value #( NAME = 'GL'        TYPE = cast #( CL_ABAP_DATADESCR=>DESCRIBE_BY_NAME( 'SAKNR' ) ) ) to LT_COMPONENTS_GL.
  append value #( NAME = 'GL_TEXT'   TYPE = cast #( CL_ABAP_DATADESCR=>DESCRIBE_BY_NAME( 'TXT50_SKAT' ) ) ) to LT_COMPONENTS_GL.

  append value #( NAME = 'ABBR'      TYPE = cast #( CL_ABAP_DATADESCR=>DESCRIBE_BY_NAME( 'ZDE_ABBR' ) ) ) to LT_COMPONENTS_ABBR.
  append value #( NAME = 'ABBR_TEXT' TYPE = cast #( CL_ABAP_DATADESCR=>DESCRIBE_BY_NAME( 'ZDE_ABBR_TEXT' ) ) ) to LT_COMPONENTS_ABBR.


  loop at LT_TEMP_PC into data(LS_PC).
    append value #( NAME = |P_{ LS_PC-PRCTR }|
                    TYPE = cast #( CL_ABAP_DATADESCR=>DESCRIBE_BY_NAME( 'FINS_VHCUR12' ) ) ) to LT_COMPONENTS_GL.

    append value #( NAME = |P_{ LS_PC-PRCTR }|
                    TYPE = cast #( CL_ABAP_DATADESCR=>DESCRIBE_BY_NAME( 'FINS_VHCUR12' ) ) ) to LT_COMPONENTS_ABBR.
  endloop.

  ""-- for comparison profit center columns
*  loop at LT_TEMP_PC into LS_PC.
*    append value #( NAME = |P_{ LS_PC-PRCTR }_C|
*                    TYPE = cast #( CL_ABAP_DATADESCR=>DESCRIBE_BY_NAME( 'FINS_VHCUR12' ) ) ) to LT_COMPONENTS_GL.
*  endloop.

  break HNAEEM_EXT.

  data(LO_STRUCT_ABBR) = CL_ABAP_STRUCTDESCR=>CREATE( LT_COMPONENTS_ABBR ).
  data(LO_TABLE_ABBR)  = CL_ABAP_TABLEDESCR=>CREATE( LO_STRUCT_ABBR ).

  data(LO_STRUCT) = CL_ABAP_STRUCTDESCR=>CREATE( LT_COMPONENTS_GL ).
  data(LO_TABLE)  = CL_ABAP_TABLEDESCR=>CREATE( LO_STRUCT ).

*  create data DY_TABLE_ABBR type handle LO_TABLE_ABBR.
  create data DY_TABLE_ABBR type handle LO_TABLE.
  create data DY_TABLE_GL type handle LO_TABLE.
  create data DY_TABLE type handle LO_TABLE.

  create data DY_TABLE_ABBR_C type handle LO_TABLE.
  create data DY_TABLE_GL_C type handle LO_TABLE.

*  assign DY_TABLE_ABBR->* to field-symbol(<FS_DYN_TABLE_ABBR>).
  assign DY_TABLE_ABBR->* to field-symbol(<FS_DYN_TABLE_ABBR>).
  assign DY_TABLE_GL->* to field-symbol(<FS_DYN_TABLE_GL>).

  assign DY_TABLE_ABBR_C->* to field-symbol(<FS_DYN_TABLE_ABBR_C>).
  assign DY_TABLE_GL_C->* to field-symbol(<FS_DYN_TABLE_GL_C>).

  assign DY_TABLE->* to field-symbol(<FS_DYN_TABLE>).
*  ASSIGN dy_table->* TO <FS_DYN_TABLE>.


*  create data DY_LINE_ABBR type handle LO_STRUCT_ABBR.
*  assign DY_LINE_ABBR->* to field-symbol(<FS_DYN_ROW_ABBR>).

  create data DY_LINE type handle LO_STRUCT.
  create data DY_LINE_ABBR type handle LO_STRUCT.

  create data DY_LINE_C type handle LO_STRUCT.
  create data DY_LINE_ABBR_C type handle LO_STRUCT.

  assign DY_LINE->* to field-symbol(<FS_DYN_ROW>).
  assign DY_LINE_ABBR->* to field-symbol(<FS_DYN_ROW_ABBR>).

  assign DY_LINE_C->* to field-symbol(<FS_DYN_ROW_C>).
  assign DY_LINE_ABBR_C->* to field-symbol(<FS_DYN_ROW_ABBR_C>).


  break HNAEEM_EXT.

  case L_RPT_TYPE.
    when 'PNL'.
      perform BUILD_PNL_DYNAMIC_PC tables LT_ABBR LT_RPT_LAYO LT_ABBR_CALC
                                   using <FS_DYN_ROW>
                                         <FS_DYN_ROW_C>
                                         <FS_DYN_ROW_ABBR>
                                         <FS_DYN_ROW_ABBR_C>
                                         <FS_DYN_TABLE_GL>
                                         <FS_DYN_TABLE_GL_C>
                                         <FS_DYN_TABLE_ABBR>
                                         <FS_DYN_TABLE_ABBR_C>.

    when 'BAL'.
  endcase.

*  loop at IT_FINAL_PC into data(LS_SRC).
**    APPEND INITIAL LINE TO <FS_DYN_TABLE_GL> ASSIGNING <fs_dyn_row>.
*    clear: <FS_DYN_ROW>, <FS_DYN_ROW_ABBR>.
*    move-corresponding LS_SRC to <FS_DYN_ROW>.
*
*
*    data(LV_COL_NAME) = |P_{ LS_SRC-PRCTR }|.
*    assign component LV_COL_NAME of structure <FS_DYN_ROW> to field-symbol(<FS_AMT>).
*    if SY-SUBRC = 0.
*      <FS_AMT> = LS_SRC-ACTUALS_YTD.
*    endif.
*    collect <FS_DYN_ROW> into <FS_DYN_TABLE_GL>.
*
*    clear: LS_SRC-GL, LS_SRC-GL_TEXT.
*    move-corresponding LS_SRC to <FS_DYN_ROW_ABBR>.
*
*    assign component LV_COL_NAME of structure <FS_DYN_ROW_ABBR> to field-symbol(<FS_AMT_ABBR>).
*    if SY-SUBRC = 0.
*      <FS_AMT_ABBR> = LS_SRC-ACTUALS_YTD.
*    endif.
*
*    collect <FS_DYN_ROW_ABBR> into <FS_DYN_TABLE_ABBR>.
*  endloop.

  try.
      CL_SALV_TREE=>FACTORY(
        importing R_SALV_TREE = GR_TREE
        changing  T_TABLE      = <FS_DYN_TABLE> ).

      data(LR_COLUMNS) = GR_TREE->GET_COLUMNS( ).

      if P_COMPAR eq 'X'.
        data(L_VIS_COMPARISON) = ABAP_TRUE.
      else.
        L_VIS_COMPARISON = ABAP_FALSE.
      endif.

      " Set headers for dynamic Profit Center columns
      loop at LT_TEMP_PC into data(LV_PC).
        data(LV_ID) = |P_{ LV_PC-PRCTR }|.
        data(LR_COL) = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( conv LVC_FNAME( LV_ID ) ) ).
*        LR_COL->SET_LONG_TEXT( |{ LV_PC-PRCTR && '-Y' && p_gjahr }| ).
        LR_COL->SET_LONG_TEXT( |PC_{ LV_PC-PRCTR }| ).
        LR_COL->SET_MEDIUM_TEXT( |PC { LV_PC-PRCTR }| ).
        LR_COL->SET_SHORT_TEXT( LV_PC-PRCTR ).
        LR_COL->SET_OUTPUT_LENGTH( 30 ).
        LR_COL->SET_FIXED_HEADER_TEXT( 'L' ).

*        data(LV_ID_C) = |P_{ LV_PC-PRCTR }_C|.
*        data(LR_COL_C) = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( conv LVC_FNAME( LV_ID_C ) ) ).
*        LR_COL_C->SET_LONG_TEXT( |{ LV_PC-PRCTR && '-Y' && p_cgjahr }| ).
*        LR_COL_C->SET_MEDIUM_TEXT( |PC { LV_PC-PRCTR }| ).
*        LR_COL_C->SET_SHORT_TEXT( LV_PC-PRCTR ).
*        LR_COL_C->SET_OUTPUT_LENGTH( 30 ).
*        lr_col_C->SET_FIXED_HEADER_TEXT( 'L' ).
*        lr_col_C->SET_VISIBLE( l_vis_comparison ).
*        lr_col_c->

      endloop.

      LR_COL = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( conv LVC_FNAME( 'ABBR' ) ) ).
      LR_COL->SET_VISIBLE( ABAP_FALSE ).

      if R_CON eq 'X'.
        LR_COL = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( conv LVC_FNAME( 'GL' ) ) ).
        LR_COL->SET_VISIBLE( ABAP_FALSE ).

        LR_COL = cast CL_SALV_COLUMN_TREE( LR_COLUMNS->GET_COLUMN( conv LVC_FNAME( 'GL_TEXT' ) ) ).
        LR_COL->SET_VISIBLE( ABAP_FALSE ).

      endif.

      perform TREE_SETTING changing GR_TREE.

*  perform COLUMN_SETTING changing GR_TREE.

      perform CREATE_TREE_PC using <FS_DYN_TABLE_ABBR>
                                   <FS_DYN_TABLE_ABBR_C>
                                    <FS_DYN_TABLE_GL>
                                    <FS_DYN_TABLE_GL_C>
                             changing GR_TREE.

      GR_TREE->SET_SCREEN_STATUS(
        PFSTATUS = 'SALV_STANDARD'
        REPORT   = SY-REPID
        SET_FUNCTIONS =  GR_TREE->C_FUNCTIONS_ALL ).

      perform SET_LAYOUT changing GR_TREE.

      perform REGISTER_EVENTS changing GR_TREE.


    catch CX_SALV_ERROR into data(LS_ERR).
*      DATA(lm1) = ls_err->GET_MESSAGE( ) .
*      DATA(lm2) = ls_err->GET_LONGTEXT( ) .
      data(LM3) = LS_ERR->GET_TEXT( ).
**      MESSAGE lm1- TYPE 'I'.
*      MESSAGE lm2 TYPE 'I'.
      message LM3 type 'I'.
  endtry.

*  data: LV_ABBR_KEY  type SALV_DE_NODE_KEY,
*        LV_GL_KEY    type SALV_DE_NODE_KEY,
*        LV_LAST_ABBR type ZDE_ABBR.
*
*  BREAK hnaeem_ext.
*  loop at <FS_DYN_TABLE_ABBR> assigning field-symbol(<FS_ROW_ABBR>).
*    assign component 'ABBR' of structure <FS_ROW_ABBR> to field-symbol(<LV_ABBR>).
*    if <LV_ABBR> <> LV_LAST_ABBR.
*      LV_LAST_ABBR = <LV_ABBR>.
*
*      perform ADD_HEADER_NODE
*        using    <FS_ROW_ABBR>
*                ''
*        changing LV_ABBR_KEY.
*    endif.
*    data(L_WHERE_COND) = 'ABBR =' && | | && `'` && <LV_ABBR> && `'`.
*    loop at <FS_DYN_TABLE_GL> assigning field-symbol(<FS_ROW>) where (L_WHERE_COND).
*      perform ADD_ITEM_NODE
*        using     <FS_ROW>
*                  LV_ABBR_KEY
*        changing  LV_GL_KEY.
*    endloop.
*  endloop.
*
**  LOOP AT <FS_DYN_TABLE_GL> ASSIGNING FIELD-SYMBOL(<FS_ROW>).
**    ASSIGN COMPONENT 'ABBR' OF STRUCTURE <FS_ROW> TO FIELD-SYMBOL(<LV_ABBR>).
**
**    " 1. Add Header Node if it's a new Group (e.g., GR, NR)
**    IF <LV_ABBR> <> LV_LAST_ABBR.
**      LV_LAST_ABBR = <LV_ABBR>.
**
**      PERFORM ADD_HEADER_NODE
**        USING    <FS_ROW>
**                ''
**        CHANGING LV_ABBR_KEY.
**    ENDIF.
**
**    " 2. Add the G/L Node as a Child of the Header
**    PERFORM ADD_ITEM_NODE
**      USING     <FS_ROW>
**                LV_ABBR_KEY
**      CHANGING  LV_GL_KEY.
**  ENDLOOP.

  GR_TREE->DISPLAY( ).

endform.
*&---------------------------------------------------------------------*
*& Form ADD_HEADER_NODE
*&---------------------------------------------------------------------*
form ADD_HEADER_NODE using P_LS_ROW   type ANY
                           P_KEY
                     changing P_HEADER_KEY type SALV_DE_NODE_KEY.
  data(LO_NODES) = GR_TREE->GET_NODES( ).

*  assign component 'ABBR_TEXT' of structure P_LS_ROW to field-symbol(<LV_TXT>).
  assign component 'ABBR' of structure P_LS_ROW to field-symbol(<LV_TXT>).

  try.
      " Add top-level node (RELATED_NODE is initial)
      data(LO_NODE) = LO_NODES->ADD_NODE(
        RELATED_NODE = P_KEY
        RELATIONSHIP = CL_GUI_COLUMN_TREE=>RELAT_LAST_CHILD
*        row_style    = if_salv_c_tree_style=>emphasized
                                          ROW_STYLE      = switch #( <LV_TXT> when 'COMP'
                                                                      then IF_SALV_C_TREE_STYLE=>EMPHASIZED_POSITIVE )
        ). " Bold for headers

      LO_NODE->SET_TEXT( conv #( <LV_TXT> ) ).
      LO_NODE->SET_DATA_ROW( P_LS_ROW ).
      P_HEADER_KEY = LO_NODE->GET_KEY( ).
    catch CX_SALV_MSG.
  endtry.
endform.
*&---------------------------------------------------------------------*
*& Form ADD_ITEM_NODE
*&---------------------------------------------------------------------*
form ADD_ITEM_NODE using P_LS_ROW   type ANY
                         P_PARENT_KEY type SALV_DE_NODE_KEY
                   changing P_CHILD_KEY.
  data(LO_NODES) = GR_TREE->GET_NODES( ).

  assign component 'GL'      of structure P_LS_ROW to field-symbol(<LV_GL>).
  assign component ' GL_TEXT' of structure P_LS_ROW to field-symbol(<LV_GTXT>).

  try.
      " Add as child of the parent key
      data(LO_NODE) = LO_NODES->ADD_NODE(
        RELATED_NODE = P_PARENT_KEY
        RELATIONSHIP = CL_GUI_COLUMN_TREE=>RELAT_LAST_CHILD ).

      LO_NODE->SET_TEXT( |{ <LV_GL> } - { <LV_GTXT> }| ).
      LO_NODE->SET_DATA_ROW( P_LS_ROW ).
      P_CHILD_KEY = LO_NODE->GET_KEY( ).
    catch CX_SALV_MSG.
  endtry.
endform.
*&---------------------------------------------------------------------*
*& Form CREATE_TREE_pc
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> <FS_DYN_TABLE_ABBR>
*&      --> <FS_DYN_TABLE_GL>
*&      <-- GR_TREE
*&---------------------------------------------------------------------*
form CREATE_TREE_PC  using   P_FS_DYN_TABLE_ABBR type ANY
                             P_FS_DYN_TABLE_ABBR_C type ANY
                             P_FS_DYN_TABLE_GL type ANY
                             P_FS_DYN_TABLE_GL_C type ANY
                     changing P_GR_TREE.

  data: LV_ABBR_KEY  type SALV_DE_NODE_KEY,
        LV_GL_KEY    type SALV_DE_NODE_KEY,
        LV_LAST_ABBR type ZDE_ABBR.

  loop at P_FS_DYN_TABLE_ABBR assigning field-symbol(<FS_ROW_ABBR>).
    assign component 'ABBR' of structure <FS_ROW_ABBR> to field-symbol(<LV_ABBR>).
    if <LV_ABBR> <> LV_LAST_ABBR.
      LV_LAST_ABBR = <LV_ABBR>.

      perform ADD_HEADER_NODE
        using    <FS_ROW_ABBR>
                ''
        changing LV_ABBR_KEY.
    endif.

    if R_DET eq 'X'.
      data(L_WHERE_COND) = 'ABBR =' && | | && `'` && <LV_ABBR> && `'`.
      loop at P_FS_DYN_TABLE_GL assigning field-symbol(<FS_ROW>) where (L_WHERE_COND).
        perform ADD_ITEM_NODE
          using     <FS_ROW>
                    LV_ABBR_KEY
          changing  LV_GL_KEY.
      endloop.
    endif.
  endloop.

break HNAEEM_EXT.
  IF P_COMPAR EQ 'X'.

    CLEAR: <fs_row_abbr>.
    assign component 'ABBR' of structure <FS_ROW_ABBR> to field-symbol(<LV_ABBR_C>).
    <lv_abbr_C> = 'COMP'.

    assign component 'ABBR_TEXT' of structure <FS_ROW_ABBR> to field-symbol(<LV_ABBR_CT>).
    <lv_abbr_CT> = 'Comparison Year-' && p_cgjahr.
    PERFORM add_header_node
      USING <fs_row_abbr>
            ''
            lv_abbr_key.

  loop at P_FS_DYN_TABLE_ABBR_C assigning field-symbol(<FS_ROW_ABBR_C>).
    assign component 'ABBR' of structure <FS_ROW_ABBR_C> to <LV_ABBR>.
    if <LV_ABBR> <> LV_LAST_ABBR.
      LV_LAST_ABBR = <LV_ABBR>.

      perform ADD_HEADER_NODE
        using    <FS_ROW_ABBR_C>
                ''
        changing LV_ABBR_KEY.
    endif.

    if R_DET eq 'X'.
      L_WHERE_COND = 'ABBR =' && | | && `'` && <LV_ABBR> && `'`.
      loop at P_FS_DYN_TABLE_GL_C assigning FIELD-SYMBOL(<FS_ROW_C>) where (L_WHERE_COND).
        perform ADD_ITEM_NODE
          using     <FS_ROW_C>
                    LV_ABBR_KEY
          changing  LV_GL_KEY.
      endloop.
    endif.
  endloop.

  ENDIF.

*  LOOP AT <FS_DYN_TABLE_GL> ASSIGNING FIELD-SYMBOL(<FS_ROW>).
*    ASSIGN COMPONENT 'ABBR' OF STRUCTURE <FS_ROW> TO FIELD-SYMBOL(<LV_ABBR>).
*
*    " 1. Add Header Node if it's a new Group (e.g., GR, NR)
*    IF <LV_ABBR> <> LV_LAST_ABBR.
*      LV_LAST_ABBR = <LV_ABBR>.
*
*      PERFORM ADD_HEADER_NODE
*        USING    <FS_ROW>
*                ''
*        CHANGING LV_ABBR_KEY.
*    ENDIF.
*
*    " 2. Add the G/L Node as a Child of the Header
*    PERFORM ADD_ITEM_NODE
*      USING     <FS_ROW>
*                LV_ABBR_KEY
*      CHANGING  LV_GL_KEY.
*  ENDLOOP.

endform.
*&---------------------------------------------------------------------*
*& Form BUILD_PNL_DYNAMIC_pc
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LT_ABBR
*&      --> LT_RPT_LAYO
*&      --> LT_ABBR_CALC
*&      --> <FS_DYN_ROW>
*&      --> <FS_DYN_ROW_ABBR>
*&      --> <FS_DYN_TABLE_GL>
*&      --> <FS_DYN_TABLE_ABBR>
*&---------------------------------------------------------------------*
form BUILD_PNL_DYNAMIC_PC  tables   LT_ABBR               structure ZFI_RPT_GL_ABBR
                                    LT_RPT_LAYO           structure ZFI_RPT_LAYO
                                    LT_ABBR_CALC          structure ZFI_ABBR_CALC
                           using    P_FS_DYN_ROW          type ANY
                                    P_FS_DYN_ROW_C        type ANY
                                    P_FS_DYN_ROW_ABBR     type ANY
                                    P_FS_DYN_ROW_ABBR_C   type ANY
                                    P_FS_DYN_TABLE_GL     type ANY
                                    P_FS_DYN_TABLE_GL_C   type ANY
                                    P_FS_DYN_TABLE_ABBR   type ANY
                                    P_FS_DYN_TABLE_ABBR_C type ANY.
  ""--- line items hierarchy build
  loop at IT_FINAL_PC into data(LS_SRC).
    clear: P_FS_DYN_ROW, P_FS_DYN_ROW_C.

    move-corresponding LS_SRC to P_FS_DYN_ROW.
    move-corresponding LS_SRC to P_FS_DYN_ROW_C.

    data(LV_COL_NAME) = |P_{ LS_SRC-PRCTR }|.
    assign component LV_COL_NAME of structure P_FS_DYN_ROW to field-symbol(<FS_AMT>).
    if SY-SUBRC = 0.
      <FS_AMT> = LS_SRC-ACTUALS_YTD.
    endif.

    assign component LV_COL_NAME of structure P_FS_DYN_ROW_C to field-symbol(<FS_AMT_C>).
    if SY-SUBRC = 0.
      <FS_AMT_C> = LS_SRC-ACTUALS_YTDC.
    endif.

*    data(LV_COL_NAME_C) = |P_{ LS_SRC-PRCTR }_C|.
*    assign component LV_COL_NAME_C of structure P_FS_DYN_ROW to field-symbol(<FS_AMT_C>).
*    if SY-SUBRC = 0.
*      <FS_AMT_C> = LS_SRC-ACTUALS_YTDC.
*    endif.

    collect P_FS_DYN_ROW into P_FS_DYN_TABLE_GL.
    collect P_FS_DYN_ROW_C into P_FS_DYN_TABLE_GL_C.
  endloop.

  data(LT_TEMP_PC) = IT_FINAL_PC[].
  sort LT_TEMP_PC by PRCTR.
  delete adjacent duplicates from LT_TEMP_PC comparing PRCTR.


  loop at LT_RPT_LAYO into data(LS_RLAYO).
    clear: P_FS_DYN_ROW_ABBR, P_FS_DYN_ROW_ABBR_C.

    loop at LT_ABBR_CALC into data(LS_CALC) where ABBR = LS_RLAYO-ABBR.


      data(L_WHERE) = 'ABBR =' && | | && `'` && LS_CALC-SOURCE_ABBR && `'`.
      loop at P_FS_DYN_TABLE_ABBR assigning field-symbol(<FS_H>) where (L_WHERE).
*        MOVE-CORRESPONDING <fs_h> TO P_FS_DYN_ROW_ABBR.

        assign component 'ABBR' of structure P_FS_DYN_ROW_ABBR to field-symbol(<FS_ABBR>).
        <FS_ABBR> = LS_RLAYO-ABBR.

        assign component 'ABBR_TEXT' of structure P_FS_DYN_ROW_ABBR to field-symbol(<FS_ABBR_TEXT>).
        <FS_ABBR_TEXT> = LS_RLAYO-ABBR_TEXT.

        loop at LT_TEMP_PC into data(LS_UNIQUE_PC).
          LV_COL_NAME = |P_{ LS_UNIQUE_PC-PRCTR }|.
*          LV_COL_NAME_C = |P_{ ls_unique_pc-PRCTR }_C|.
          assign component LV_COL_NAME of structure P_FS_DYN_ROW_ABBR to <FS_AMT>.
          assign component LV_COL_NAME of structure <FS_H> to field-symbol(<FS_AMT_H>).

*          assign component LV_COL_NAME_C of structure P_FS_DYN_ROW_ABBR to <FS_AMT_C>.
*          assign component LV_COL_NAME_C of structure <fs_h> to FIELD-SYMBOL(<FS_AMT_h_C>).

          case LS_CALC-OPERATOR.
            when '+'.
              <FS_AMT> = <FS_AMT> + <FS_AMT_H>.
*              <fs_amt_c> = <fs_amt_c> + <fs_amt_h_c>.

            when '-'.
              <FS_AMT> = <FS_AMT> - <FS_AMT_H>.
*              <fs_amt_c> = <fs_amt_c> - <fs_amt_h_c>.

            when '/'.
              try.
                  <FS_AMT> = ( <FS_AMT> / <FS_AMT_H> ) * 100.
*                <fs_amt_c> = ( <fs_amt_c> / <fs_amt_h_c> ) * 100.
                catch CX_SY_ZERODIVIDE.
              endtry.

          endcase.
        endloop.

*        case LS_CALC-OPERATOR.
*          when '+'.
*            loop at IT_FINAL_pc into LS_SRC where ABBR = LS_CALC-SOURCE_ABBR.
*              LV_COL_NAME = |P_{ LS_SRC-PRCTR }|.
*              assign component LV_COL_NAME of structure P_FS_DYN_ROW_ABBR to <FS_AMT>.
*              if SY-SUBRC = 0.
*                <FS_AMT> = <FS_AMT> + LS_SRC-ACTUALS_YTD.
*              endif.
*            endloop.
*
*          when '-'.
*            loop at IT_FINAL_pc into LS_SRC where ABBR = LS_CALC-SOURCE_ABBR.
*              LV_COL_NAME = |P_{ LS_SRC-PRCTR }|.
*              assign component LV_COL_NAME of structure P_FS_DYN_ROW_ABBR to <FS_AMT>.
*              if SY-SUBRC = 0.
*                <FS_AMT> = <FS_AMT> - LS_SRC-ACTUALS_YTD.
*              endif.
*            endloop.
*
*          when '/'.
*            loop at IT_FINAL_pc into LS_SRC where ABBR = LS_CALC-SOURCE_ABBR.
*              LV_COL_NAME = |P_{ LS_SRC-PRCTR }|.
*              assign component LV_COL_NAME of structure P_FS_DYN_ROW_ABBR to <FS_AMT>.
*              if SY-SUBRC = 0.
*
*                TRY.
*                  <FS_AMT> = ( <FS_AMT> / LS_SRC-ACTUALS_YTD ) * 100.
*                CATCH CX_SY_ZERODIVIDE.
*                ENDTRY.
*
*              endif.
*            endloop.
*
*        endcase.

      endloop.

      ""-- for comparison data
      loop at P_FS_DYN_TABLE_ABBR_C assigning field-symbol(<FS_H_C>) where (L_WHERE).

        assign component 'ABBR' of structure P_FS_DYN_ROW_ABBR_C to field-symbol(<FS_ABBR_C>).
        <FS_ABBR_C> = LS_RLAYO-ABBR.

        assign component 'ABBR_TEXT' of structure P_FS_DYN_ROW_ABBR_C to field-symbol(<FS_ABBR_TEXT_C>).
        <FS_ABBR_TEXT_C> = LS_RLAYO-ABBR_TEXT.

        loop at LT_TEMP_PC into LS_UNIQUE_PC.
          LV_COL_NAME = |P_{ LS_UNIQUE_PC-PRCTR }|.
          assign component LV_COL_NAME of structure P_FS_DYN_ROW_ABBR_C to <FS_AMT_C>.
          assign component LV_COL_NAME of structure <FS_H_C> to field-symbol(<FS_AMT_H_C>).

          case LS_CALC-OPERATOR.
            when '+'.
              <FS_AMT_C> = <FS_AMT_C> + <FS_AMT_H_C>..

            when '-'.
              <FS_AMT_C> = <FS_AMT_C> - <FS_AMT_H_C>.

            when '/'.
              try.
                  <FS_AMT_C> = ( <FS_AMT_C> / <FS_AMT_H_C> ) * 100.
                catch CX_SY_ZERODIVIDE.
              endtry.

          endcase.
        endloop.
      endloop.

    endloop.
    if SY-SUBRC <> 0.
      perform BUILD_HEADER_TABLE_PC tables LT_ABBR using LS_RLAYO-ABBR
                                                         P_FS_DYN_ROW_ABBR
                                                         P_FS_DYN_TABLE_ABBR.

      perform BUILD_HEADER_TABLE_PC_COMPARE tables LT_ABBR using LS_RLAYO-ABBR
                                                         P_FS_DYN_ROW_ABBR_C
                                                         P_FS_DYN_TABLE_ABBR_C.

    else.
      collect P_FS_DYN_ROW_ABBR into P_FS_DYN_TABLE_ABBR.
      collect P_FS_DYN_ROW_ABBR_C into P_FS_DYN_TABLE_ABBR_C.
    endif.

  endloop.


endform.
*&---------------------------------------------------------------------*
*& Form build_header_table_pc
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LT_ABBR
*&      --> LS_RLAYO_ABBR
*&      --> P_FS_DYN_ROW_ABBR
*&      --> P_FS_DYN_TABLE_ABBR
*&---------------------------------------------------------------------*
form BUILD_HEADER_TABLE_PC  tables   P_LT_ABBR structure ZFI_RPT_GL_ABBR
                            using    P_ABBR
                                     P_FS_DYN_ROW_ABBR type ANY
                                     P_FS_DYN_TABLE_ABBR type ANY.

  loop at IT_FINAL_PC into data(LS_SRC) where ABBR = P_ABBR.
    clear: P_FS_DYN_ROW_ABBR.

    clear: LS_SRC-GL, LS_SRC-GL_TEXT.
    move-corresponding LS_SRC to P_FS_DYN_ROW_ABBR.

    data(LV_COL_NAME) = |P_{ LS_SRC-PRCTR }|.
    assign component LV_COL_NAME of structure P_FS_DYN_ROW_ABBR to field-symbol(<FS_AMT_ABBR>).
    if SY-SUBRC = 0.
      <FS_AMT_ABBR> = LS_SRC-ACTUALS_YTD.
    endif.

*    data(LV_COL_NAME_C) = |P_{ LS_SRC-PRCTR }_C|.
*    assign component LV_COL_NAME_C of structure P_FS_DYN_ROW_ABBR to field-symbol(<FS_AMT_ABBR_C>).
*    if SY-SUBRC = 0.
*      <FS_AMT_ABBR_C> = LS_SRC-ACTUALS_YTDC.
*    endif.

    collect P_FS_DYN_ROW_ABBR into P_FS_DYN_TABLE_ABBR.
  endloop.
  if SY-SUBRC <> 0.
    clear: P_FS_DYN_ROW_ABBR.
    assign component 'ABBR' of structure P_FS_DYN_ROW_ABBR to field-symbol(<FS_ABBR>).
    <FS_ABBR> = P_ABBR.

    assign component 'ABBR_TEXT' of structure P_FS_DYN_ROW_ABBR to field-symbol(<FS_ABBR_TEXT>).
    <FS_ABBR_TEXT> = P_LT_ABBR[ ABBR = P_ABBR ]-ABBR_TEXT.
    collect P_FS_DYN_ROW_ABBR into P_FS_DYN_TABLE_ABBR.
  endif.


endform.
*&---------------------------------------------------------------------*
*& Form BUILD_HEADER_TABLE_PC_COMPARE
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LT_ABBR
*&      --> LS_RLAYO_ABBR
*&      --> P_FS_DYN_ROW_ABBR_C
*&      --> P_FS_DYN_TABLE_ABBR_C
*&---------------------------------------------------------------------*
form BUILD_HEADER_TABLE_PC_COMPARE  tables   P_LT_ABBR structure ZFI_RPT_GL_ABBR
                                    using    P_ABBR
                                             P_FS_DYN_ROW_ABBR_C TYPE any
                                             P_FS_DYN_TABLE_ABBR_C TYPE any.

  loop at IT_FINAL_PC into data(LS_SRC) where ABBR = P_ABBR.
    clear: P_FS_DYN_ROW_ABBR_C.

    clear: LS_SRC-GL, LS_SRC-GL_TEXT.
    move-corresponding LS_SRC to P_FS_DYN_ROW_ABBR_C.

    data(LV_COL_NAME) = |P_{ LS_SRC-PRCTR }|.
    assign component LV_COL_NAME of structure P_FS_DYN_ROW_ABBR_C to field-symbol(<FS_AMT_ABBR>).
    if SY-SUBRC = 0.
      <FS_AMT_ABBR> = LS_SRC-ACTUALS_YTDC.
    endif.

    collect P_FS_DYN_ROW_ABBR_C into P_FS_DYN_TABLE_ABBR_C.
  endloop.
  if SY-SUBRC <> 0.
    clear: P_FS_DYN_ROW_ABBR_C.
    assign component 'ABBR' of structure P_FS_DYN_ROW_ABBR_C to field-symbol(<FS_ABBR>).
    <FS_ABBR> = P_ABBR.

    assign component 'ABBR_TEXT' of structure P_FS_DYN_ROW_ABBR_C to field-symbol(<FS_ABBR_TEXT>).
    <FS_ABBR_TEXT> = P_LT_ABBR[ ABBR = P_ABBR ]-ABBR_TEXT.
    collect P_FS_DYN_ROW_ABBR_C into P_FS_DYN_TABLE_ABBR_C.
  endif.

endform.
