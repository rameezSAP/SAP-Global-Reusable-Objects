class ZCL_FUNCTIONS_GLOBAL definition
  public
  final
  create public .

public section.

  data MT_DATA type ref to DATA .
  constants SENDER type AD_SMTPADR value 'sender@mail.com' ##NO_TEXT.

  methods CONSTRUCTOR
    importing
      !IV_FILENAME type RLGRAP-FILENAME
      !IV_LAST_COLUMN_NUMBER type I
      !IV_NUMBER_OF_ROWS type I
      !IV_FIRST_DATA_ROW type I default 4
      !IV_NAMES_ROW type I default 1
      !IV_DATAELEMENTS_ROW type I default 2 .
  methods DISPLAY .
  class-methods SEND_EMAIL
    importing
      value(SUBJECT) type SO_OBJ_DES
      value(BODY) type BCSY_TEXT
      value(T_RECIPIENTS) type ZTT_RECIPIENT
      value(T_CC) type ZTT_CARBONCOPY optional
      value(T_BCC) type ZTT_BLINDCARBONCOPY optional
      value(T_ATTACHMENTS) type ZTT_ATTACHMENT_MAIL optional
      value(T_SAPRECIP) type ZTT_SAPRECIPIENT optional .
  class-methods CREATE_BP
    importing
      value(BP_CATEGORY) type BU_TYPE
      value(BP_GROUP) type BU_GROUP
      value(I_CENTRALDATA) type BAPIBUS1006_CENTRAL
      value(I_CENTRALDATAPERSON) type BAPIBUS1006_CENTRAL_PERSON optional
      value(I_CENTRALDATAORG) type BAPIBUS1006_CENTRAL_ORGAN optional
      value(I_CENTRALDATAGROUP) type BAPIBUS1006_CENTRAL_GROUP optional
      value(I_ADDRESSDATA) type BAPIBUS1006_ADDRESS optional
      value(T_TELEFONDATA) type BAPIADTEL_T optional
      value(T_EMAILDATA) type BAPIADSMTP_T optional
      value(T_ROLE) type ZTT_BP_ROLE optional
    exporting
      value(BP) type BAPIBUS1006_HEAD-BPARTNER
      value(T_RET) type BAPIRET2_T .
  class-methods UPDATE_KNB1
    importing
      value(I_KUNNR) type KUNNR
      value(T_COMPDATA) type CMDS_EI_COMPANY_T
    exporting
      value(T_RET) type BAPIRET2_T .
  class-methods BP_EXTEND_ROLE
    importing
      value(BP) type BAPIBUS1006_HEAD-BPARTNER
      value(T_ROLE) type ZTT_BP_ROLE
    exporting
      value(T_RET) type BAPIRET2_T .
  class-methods CALC_30_DAYS_DIFF
    importing
      value(I_DATE_FROM) type SY-DATUM
      value(I_DATE_TO) type SY-DATUM
    returning
      value(RE_DAYS) type I .
  class-methods CONVERT_DATE_INTERNAL
    importing
      value(I_DATE_STRING) type STRING
    exporting
      value(E_DATE_INTERNAL) type DATUM .
  class-methods UPDATE_KNVV
    importing
      value(I_KUNNR) type KUNNR
      value(T_SALESDATA) type CMDS_EI_SALES_T
    exporting
      value(T_RET) type BAPIRET2_T .
  class-methods UPDATE_CENTRAL
    importing
      value(I_KUNNR) type KUNNR
      value(IS_TAXIND) type CMDS_EI_CMD_TAX_IND optional
    exporting
      value(T_RET) type BAPIRET2_T .
  class-methods CONVERT_TREE_TO_XLSX_SAVE
    importing
      value(IR_TREE) type ref to CL_SALV_TREE optional
      value(IR_TABLE) type ref to CL_SALV_TABLE optional
      value(I_COLHEADING) type STRING optional
      value(I_CPROG) type SY-REPID
      value(I_COLHEADING_COMPARISON) type STRING optional
      value(ITR_PERIOD) type PIQ_SELOPT_T optional
      value(ITR_PERIOD_COMPARISON) type PIQ_SELOPT_T optional
      value(I_RPT_TYPE) type ZDE_RPT_TYPE optional .
  class-methods CONVERT_TREE2XLSX_ABAP2XLSX
    importing
      value(IR_TREE) type ref to CL_SALV_TREE optional
      value(IR_TABLE) type ref to CL_SALV_TABLE optional
      value(I_CPROG) type SY-REPID
      value(I_RPT_TYPE) type ZDE_RPT_TYPE optional .
  PROTECTED SECTION..

private section.

  types:
    BEGIN OF ty_tab,
             name    TYPE char30,
             dt_name TYPE char30,
           END OF ty_tab .
  types:
    tt_tab TYPE TABLE OF ty_tab WITH EMPTY KEY .

  data:
    mt_excel_data         TYPE TABLE OF alsmex_tabline .
  data MT_NAME_DATAELEMENT type TT_TAB .
  data MT_COMPONENTS type CL_ABAP_STRUCTDESCR=>COMPONENT_TABLE .
  data MS_DATA type ref to DATA .
  data MV_FILENAME type RLGRAP-FILENAME .
  data MV_LAST_COLUMN_NUMBER type I .
  data MV_NUMBER_OF_ROWS type I .
  data MV_FIRST_DATA_ROW type I .
  data MV_NAMES_ROW type I .
  data MV_DATAELEMENTS_ROW type I .
  data MO_SALV type ref to CL_SALV_TABLE .

  methods UPLOAD_EXCEL .
  methods BUILD_TABLE_FROM_EXCEL .
  methods BUILD_COMPONENTS_TABLE
    returning
      value(RT_COMPONENTS) type CL_ABAP_STRUCTDESCR=>COMPONENT_TABLE .
  methods FILL_DATA_TABLE .
  methods GET_COLUMN_NAMES .
  class-methods CHANGE_COLUMN_HEADING
    importing
      value(I_COLUMNAME) type LVC_FNAME
      value(I_TEXT_SHORT) type SCRTEXT_S optional
      value(I_TEXT_MEDIUM) type SCRTEXT_M optional
      value(I_TEXT_LONG) type SCRTEXT_L
      value(I_VISIBLE) type ABAP_BOOL default 'X'
    changing
      value(C_TABLE) type ref to CL_SALV_TABLE .
  class-methods PNL_COLUMN_SETTING
    importing
      value(I_MONTH_HEAD_SUB_STRING) type STRING
      value(I_MONTH_HEAD_COMP_SUB_STRING) type STRING
      value(ITR_PERIOD) type PIQ_SELOPT_T
      value(ITR_PERIOD_COMPARISON) type PIQ_SELOPT_T
      value(I_TREE) type ref to CL_SALV_TREE optional
    changing
      value(C_TABLE) type ref to CL_SALV_TABLE .
  class-methods BAL_COLUMN_SETTING
    importing
      value(I_MONTH_HEAD_SUB_STRING) type STRING
      value(I_MONTH_HEAD_COMP_SUB_STRING) type STRING
      value(ITR_PERIOD) type PIQ_SELOPT_T
      value(ITR_PERIOD_COMPARISON) type PIQ_SELOPT_T
    changing
      value(C_TABLE) type ref to CL_SALV_TABLE .
  class-methods VENDOR_AGING_COLUMN_SETTING
    changing
      value(C_TABLE) type ref to CL_SALV_TABLE .
  class-methods TREE_TO_TABLE_COLUMN_SETTING
    importing
      value(IO_TREE) type ref to CL_SALV_TREE
    changing
      value(C_TABLE) type ref to CL_SALV_TABLE .
ENDCLASS.



CLASS ZCL_FUNCTIONS_GLOBAL IMPLEMENTATION.


  METHOD VENDOR_AGING_COLUMN_SETTING.

**      CALL METHOD zcl_functions_global=>change_column_heading
**        EXPORTING
**          i_columname   = 'BUKRS'
**          i_text_short  = CONV scrtext_s( 'colhead2' )
**          i_text_medium = CONV scrtext_m( 'colhead2' )
**          i_text_long   = CONV scrtext_l( 'colhead2' )
***          i_visible     = lv_visible
**        CHANGING
**          c_table       = c_table.

** CALL METHOD zcl_functions_global=>change_column_heading
**        EXPORTING
**          i_columname   = 'BUKRS'
**          i_text_short  = CONV scrtext_s( 'colhead2' )
**          i_text_medium = CONV scrtext_m( 'colhead2' )
**          i_text_long   = CONV scrtext_l( 'colhead2' )
***          i_visible     = lv_visible
**        CHANGING
**          c_table       = c_table.


"==================== HEADER ====================

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'FB_PRCTR'
    i_text_short  = CONV scrtext_s( 'Profit Ctr' )
    i_text_medium = CONV scrtext_m( 'Profit Center' )
    i_text_long   = CONV scrtext_l( 'Profit Center' )
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'FB_SEGMENT'
    i_text_short  = CONV scrtext_s( 'FB Segment' )
    i_text_medium = CONV scrtext_m( 'FB Segment' )
    i_text_long   = CONV scrtext_l( 'FB Segment' )
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'BUKRS'
    i_text_short  = CONV scrtext_s( 'Company Code' )
    i_text_medium = CONV scrtext_m( 'Company Code' )
    i_text_long   = CONV scrtext_l( 'Company Code' )
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'NAME1'
    i_text_short  = CONV scrtext_s( 'Supp. Name' )
    i_text_medium = CONV scrtext_m( 'Supplier Name' )
    i_text_long   = CONV scrtext_l( 'Supplier Name' )
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'HKONT'
    i_text_short  = CONV scrtext_s( 'G/L Acc.' )
    i_text_medium = CONV scrtext_m( 'G/L Account' )
    i_text_long   = CONV scrtext_l( 'G/L Account' )
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'TXT20'
    i_text_short  = CONV scrtext_s( 'G/L TXT.' )
    i_text_medium = CONV scrtext_m( 'G/L Acc. Text' )
    i_text_long   = CONV scrtext_l( 'G/L Acc. Text' )
  CHANGING
    c_table       = c_table.


"==================== AMOUNTS ====================

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'WRBTR'
    i_text_short  = CONV scrtext_s( 'Total Open' )
    i_text_medium = CONV scrtext_m( 'Total Open Items' )
    i_text_long   = CONV scrtext_l( 'Total Open Items' )
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'HWAER'
    i_text_short  = CONV scrtext_s( 'LCurr' )
    i_text_medium = CONV scrtext_m( 'Local Currency' )
    i_text_long   = CONV scrtext_l( 'Local Currency' )
  CHANGING
    c_table       = c_table.


"==================== AGING (HIDDEN) ====================

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'SEGMENT_AMT'
    i_text_short  = CONV scrtext_s( 'Not Due' )
    i_text_medium = CONV scrtext_m( 'Not Due' )
    i_text_long   = CONV scrtext_l( 'Not Due' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'PERCENT'
    i_text_short  = CONV scrtext_s( '%' )
    i_text_medium = CONV scrtext_m( '%' )
    i_text_long   = CONV scrtext_l( '%' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'SEGMENT0'
    i_text_short  = CONV scrtext_s( '<11 D' )
    i_text_medium = CONV scrtext_m( '<11 D' )
    i_text_long   = CONV scrtext_l( '<11 D' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'PERCENT0'
    i_text_short  = CONV scrtext_s( '%' )
    i_text_medium = CONV scrtext_m( '%' )
    i_text_long   = CONV scrtext_l( '%' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'SEGMENT1'
    i_text_short  = CONV scrtext_s( '11D - 20D' )
    i_text_medium = CONV scrtext_m( '11D - 20D' )
    i_text_long   = CONV scrtext_l( '11D - 20D' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'PERCENT1'
    i_text_short  = CONV scrtext_s( '%' )
    i_text_medium = CONV scrtext_m( '%' )
    i_text_long   = CONV scrtext_l( '%' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'SEGMENT2'
    i_text_short  = CONV scrtext_s( '21D - 30D' )
    i_text_medium = CONV scrtext_m( '21D - 30D' )
    i_text_long   = CONV scrtext_l( '21D - 30D' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'PERCENT2'
    i_text_short  = CONV scrtext_s( '%' )
    i_text_medium = CONV scrtext_m( '%' )
    i_text_long   = CONV scrtext_l( '%' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'SEGMENT3'
    i_text_short  = CONV scrtext_s( '31D - 60D' )
    i_text_medium = CONV scrtext_m( '31D - 60D' )
    i_text_long   = CONV scrtext_l( '31D - 60D' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'PERCENT3'
    i_text_short  = CONV scrtext_s( '%' )
    i_text_medium = CONV scrtext_m( '%' )
    i_text_long   = CONV scrtext_l( '%' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'SEGMENT4'
    i_text_short  = CONV scrtext_s( '61D - 90D' )
    i_text_medium = CONV scrtext_m( '61D - 90D' )
    i_text_long   = CONV scrtext_l( '61D - 90D' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'PERCENT4'
    i_text_short  = CONV scrtext_s( '%' )
    i_text_medium = CONV scrtext_m( '%' )
    i_text_long   = CONV scrtext_l( '%' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'SEGMENT5'
    i_text_short  = CONV scrtext_s( '91D - 180D' )
    i_text_medium = CONV scrtext_m( '91D - 180D' )
    i_text_long   = CONV scrtext_l( '91D - 180D' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'PERCENT5'
    i_text_short  = CONV scrtext_s( '%' )
    i_text_medium = CONV scrtext_m( '%' )
    i_text_long   = CONV scrtext_l( '%' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'SEGMENT6'
    i_text_short  = CONV scrtext_s( '181D - 360D' )
    i_text_medium = CONV scrtext_m( '181D - 360D' )
    i_text_long   = CONV scrtext_l( '181D - 360D' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'PERCENT6'
    i_text_short  = CONV scrtext_s( '%' )
    i_text_medium = CONV scrtext_m( '%' )
    i_text_long   = CONV scrtext_l( '%' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'SEGMENT7'
    i_text_short  = CONV scrtext_s( '361D - 720D' )
    i_text_medium = CONV scrtext_m( '361D - 720D' )
    i_text_long   = CONV scrtext_l( '361D - 720D' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'PERCENT7'
    i_text_short  = CONV scrtext_s( '%' )
    i_text_medium = CONV scrtext_m( '%' )
    i_text_long   = CONV scrtext_l( '%' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'SEGMENT8'
    i_text_short  = CONV scrtext_s( '721D+' )
    i_text_medium = CONV scrtext_m( '721D+' )
    i_text_long   = CONV scrtext_l( '721D+' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'PERCENT8'
    i_text_short  = CONV scrtext_s( '%' )
    i_text_medium = CONV scrtext_m( '%' )
    i_text_long   = CONV scrtext_l( '%' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.


      CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'TXDAT_FROM'
    i_text_short  = CONV scrtext_s( 'Tax Fr' )
    i_text_medium = CONV scrtext_m( 'Tax Valid From' )
    i_text_long   = CONV scrtext_l( 'Tax Rate Valid From' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.


            CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'FCSL'
    i_text_short  = CONV scrtext_s( 'AmtFunc' )
    i_text_medium = CONV scrtext_m( 'Amt Functional Curr' )
    i_text_long   = CONV scrtext_l( 'Amount in Functional Currency' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.


      " functional currency → RFCCUR
      CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'RFCCUR'
    i_text_short  = CONV scrtext_s( 'Func Curr' )
    i_text_medium = CONV scrtext_m( 'Functional Currency' )
    i_text_long   = CONV scrtext_l( 'Functional Currency' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.

      " tax in reporting currency → LWSTS
      CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'LWSTS'
    i_text_short  = CONV scrtext_s( 'TaxRep' )
    i_text_medium = CONV scrtext_m( 'Tax Reporting Curr' )
    i_text_long   = CONV scrtext_l( 'Tax in Reporting Currency' )
    i_visible     = abap_false
  CHANGING
    c_table       = c_table.

"==================== TOTALS ====================

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'NOT_DUE_TOT'
    i_text_short  = CONV scrtext_s( 'Not.D Tot' )
    i_text_medium = CONV scrtext_m( 'Not Due Total' )
    i_text_long   = CONV scrtext_l( 'Not Due Total' )
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'OVR_DUE_TOT'
    i_text_short  = CONV scrtext_s( 'Ov.D Tot' )
    i_text_medium = CONV scrtext_m( 'Over Due Total' )
    i_text_long   = CONV scrtext_l( 'Over Due Total' )
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'TOTAL_AMT'
    i_text_short  = CONV scrtext_s( 'Grand Tot.' )
    i_text_medium = CONV scrtext_m( 'Grand Total' )
    i_text_long   = CONV scrtext_l( 'Grand Total' )
  CHANGING
    c_table       = c_table.

"==================== NOT_DUE BUCKETS ====================

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'NOT_DUE1'
    i_text_short  = CONV scrtext_s( '-30' )
    i_text_medium = CONV scrtext_m( '-30' )
    i_text_long   = CONV scrtext_l( '-30' )
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'NOT_DUE2'
    i_text_short  = CONV scrtext_s( '-60' )
    i_text_medium = CONV scrtext_m( '-60' )
    i_text_long   = CONV scrtext_l( '-60' )
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'NOT_DUE3'
    i_text_short  = CONV scrtext_s( '-90' )
    i_text_medium = CONV scrtext_m( '-90' )
    i_text_long   = CONV scrtext_l( '-90' )
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'NOT_DUE4'
    i_text_short  = CONV scrtext_s( '-120' )
    i_text_medium = CONV scrtext_m( '-120' )
    i_text_long   = CONV scrtext_l( '-120' )
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'NOT_DUE5'
    i_text_short  = CONV scrtext_s( '-180' )
    i_text_medium = CONV scrtext_m( '-180' )
    i_text_long   = CONV scrtext_l( '-180' )
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'NOT_DUE6'
    i_text_short  = CONV scrtext_s( '-180+' )
    i_text_medium = CONV scrtext_m( '-180+' )
    i_text_long   = CONV scrtext_l( '-180+' )
  CHANGING
    c_table       = c_table.

"==================== NOT_DUE TOTAL ====================

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'NOT_DUE_TOT'
    i_text_short  = CONV scrtext_s( 'Not.D Tot' )
    i_text_medium = CONV scrtext_m( 'Not Due Total' )
    i_text_long   = CONV scrtext_l( 'Not Due Total' )
  CHANGING
    c_table       = c_table.

"==================== OVR_DUE BUCKETS ====================

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'OVR_DUE1'
    i_text_short  = CONV scrtext_s( '30' )
    i_text_medium = CONV scrtext_m( '30' )
    i_text_long   = CONV scrtext_l( '30' )
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'OVR_DUE2'
    i_text_short  = CONV scrtext_s( '60' )
    i_text_medium = CONV scrtext_m( '60' )
    i_text_long   = CONV scrtext_l( '60' )
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'OVR_DUE3'
    i_text_short  = CONV scrtext_s( '90' )
    i_text_medium = CONV scrtext_m( '90' )
    i_text_long   = CONV scrtext_l( '90' )
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'OVR_DUE4'
    i_text_short  = CONV scrtext_s( '120' )
    i_text_medium = CONV scrtext_m( '120' )
    i_text_long   = CONV scrtext_l( '120' )
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'OVR_DUE5'
    i_text_short  = CONV scrtext_s( '180' )
    i_text_medium = CONV scrtext_m( '180' )
    i_text_long   = CONV scrtext_l( '180' )
  CHANGING
    c_table       = c_table.

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'OVR_DUE6'
    i_text_short  = CONV scrtext_s( '+180' )
    i_text_medium = CONV scrtext_m( '+180' )
    i_text_long   = CONV scrtext_l( '+180' )
  CHANGING
    c_table       = c_table.

"==================== GRAND TOTAL ====================

CALL METHOD zcl_functions_global=>change_column_heading
  EXPORTING
    i_columname   = 'TOTAL_AMT'
    i_text_short  = CONV scrtext_s( 'Grand Tot.' )
    i_text_medium = CONV scrtext_m( 'Grand Total' )
    i_text_long   = CONV scrtext_l( 'Grand Total' )
  CHANGING
    c_table       = c_table.


      ENDMETHOD.


  METHOD upload_excel.



    cl_progress_indicator=>progress_indicate(
      EXPORTING
        i_text               = |Uploading excel file...|
        i_processed          = 0
        i_total              = 1
        i_output_immediately = abap_false
    ).

    CALL FUNCTION 'ALSM_EXCEL_TO_INTERNAL_TABLE'
      EXPORTING
        filename                = mv_filename
        i_begin_col             = 1
        i_begin_row             = 1
        i_end_col               = mv_last_column_number
        i_end_row               = mv_number_of_rows
      TABLES
        intern                  = mt_excel_data
      EXCEPTIONS
        inconsistent_parameters = 1
        upload_ole              = 2
        OTHERS                  = 3.
    IF sy-subrc <> 0.

    ENDIF.

    me->build_table_from_excel( ).
    me->fill_data_table( ).

  ENDMETHOD.


  method UPDATE_KNVV.

    data(LS_SALES_DATA) = value CMDS_EI_CMD_SALES( CURRENT_STATE = SPACE
                                                    SALES = T_SALESDATA
                                                   ).

    data(LT_CUSTOMER) = value CMDS_EI_EXTERN_T(
                                                ( HEADER-OBJECT_INSTANCE = |{ I_KUNNR alpha = in }|
                                                  HEADER-OBJECT_TASK     = 'M'
*                                                            central_data = ls_central_data
*                                                          company_data = ls_comp_data
                                                    SALES_DATA = LS_SALES_DATA
                                                 )
                                              ).

    data(LS_MASTER_DATA) = value CMDS_EI_MAIN( CUSTOMERS = LT_CUSTOMER ).

    CMD_EI_API=>INITIALIZE( ).

    call function 'BAPI_TRANSACTION_COMMIT'
      exporting
        WAIT = 'X'.


    call method CMD_EI_API=>LOCK
      exporting
        IV_KUNNR = |{ I_KUNNR alpha = in }|
*       iv_mode_kna1 = 'E'
*       iv_mandt = SY-MANDT
*       iv_collect   = ' '
*       iv_wait  = SPACE
*       iv_scope = '2'
*       iv_x_kunnr   = SPACE
      importing
        ES_ERROR = data(ERR_LOCK).

    call method CMD_EI_API=>MAINTAIN_BAPI
      exporting
        IV_TEST_RUN              = SPACE
        IV_COLLECT_MESSAGES      = 'X'
        IS_MASTER_DATA           = LS_MASTER_DATA
      importing
        ES_MASTER_DATA_CORRECT   = data(LS_MASTER_DATA_CORRECT)
        ES_MESSAGE_CORRECT       = data(LS_MESSAGE_CORRECT)
        ES_MASTER_DATA_DEFECTIVE = data(LS_MASTER_DATA_DEFECTIVE)
        ES_MESSAGE_DEFECTIVE     = data(LS_MESSAGE_DEFECTIVE).

    if LS_MESSAGE_DEFECTIVE-IS_ERROR = 'X'.
      read table LS_MESSAGE_DEFECTIVE-MESSAGES into data(LS_MSG) with key TYPE = 'E'.
      if SY-SUBRC = 0.
        t_Ret[] = LS_MESSAGE_DEFECTIVE-MESSAGES[].
        rollback work.
      endif.

    else.
      call function 'BAPI_TRANSACTION_COMMIT'
        exporting
          WAIT = 'X'.

    endif.

    call method CMD_EI_API=>UNLOCK
      exporting
        IV_KUNNR = |{ I_KUNNR alpha = in }|
*       iv_mode_kna1 = 'E'
*       iv_mandt = SY-MANDT
*       iv_x_kunnr   = SPACE
*       iv_scope = '3'
*       iv_synchron  = SPACE
*       iv_collect   = ' '
      importing
        ES_ERROR = data(ERR_UNLOCK).


  endmethod.


  method UPDATE_KNB1.



            DATA(ls_comp_data) = VALUE cmds_ei_cmd_company( current_state = space
                                                            company = t_compdata
                                                           ).

            DATA(lt_customer) = VALUE cmds_ei_extern_t(
                                                        ( header-object_instance = |{ i_kunnr ALPHA = IN }|
                                                          header-object_task     = 'M'
*                                                            central_data = ls_central_data
                                                          company_data = ls_comp_data
*                                                            sales_data = ls_sales_data
                                                         )
                                                      ).

            DATA(ls_master_data) = VALUE cmds_ei_main( customers = lt_customer ).

            cmd_ei_api=>initialize( ).

              CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
                EXPORTING
                  wait = 'X'.


            CALL METHOD cmd_ei_api=>lock
              EXPORTING
                iv_kunnr = |{ i_kunnr ALPHA = IN }|
*               iv_mode_kna1 = 'E'
*               iv_mandt = SY-MANDT
*               iv_collect   = ' '
*               iv_wait  = SPACE
*               iv_scope = '2'
*               iv_x_kunnr   = SPACE
              IMPORTING
                es_error = DATA(err_lock).

            CALL METHOD cmd_ei_api=>maintain_bapi
              EXPORTING
                iv_test_run              = space
                iv_collect_messages      = 'X'
                is_master_data           = ls_master_data
              IMPORTING
                es_master_data_correct   = DATA(ls_master_data_correct)
                es_message_correct       = DATA(ls_message_correct)
                es_master_data_defective = DATA(ls_master_data_defective)
                es_message_defective     = DATA(ls_message_defective).

            IF ls_message_defective-is_error = 'X'.
              READ TABLE ls_message_defective-messages INTO DATA(ls_msg) WITH KEY type = 'E'.
              IF sy-subrc = 0.
                t_Ret[] = ls_message_defective-messages[].
                ROLLBACK WORK.
              ENDIF.

            ELSE.
              CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
                EXPORTING
                  wait = 'X'.

            ENDIF.

            CALL METHOD cmd_ei_api=>unlock
              EXPORTING
                iv_kunnr = |{ i_kunnr ALPHA = IN }|
*               iv_mode_kna1 = 'E'
*               iv_mandt = SY-MANDT
*               iv_x_kunnr   = SPACE
*               iv_scope = '3'
*               iv_synchron  = SPACE
*               iv_collect   = ' '
              IMPORTING
                es_error = DATA(err_unlock).

  endmethod.


  method UPDATE_CENTRAL.


    data(LS_CENTRAL_DATA) = value CMDS_EI_CENTRAL_DATA(
*                                                                current_state = space
                                                        TAX_IND = IS_TAXIND
                                                   ).

    data(LT_CUSTOMER) = value CMDS_EI_EXTERN_T(
                                                ( HEADER-OBJECT_INSTANCE = |{ I_KUNNR alpha = in }|
                                                  HEADER-OBJECT_TASK     = 'M'
                                                    CENTRAL_DATA = LS_CENTRAL_DATA
*                                                          company_data = ls_comp_data
*                                                            sales_data = ls_sales_data
                                                 )
                                              ).

    data(LS_MASTER_DATA) = value CMDS_EI_MAIN( CUSTOMERS = LT_CUSTOMER ).

    CMD_EI_API=>INITIALIZE( ).

    call function 'BAPI_TRANSACTION_COMMIT'
      exporting
        WAIT = 'X'.


    call method CMD_EI_API=>LOCK
      exporting
        IV_KUNNR = |{ I_KUNNR alpha = in }|
*       iv_mode_kna1 = 'E'
*       iv_mandt = SY-MANDT
*       iv_collect   = ' '
*       iv_wait  = SPACE
*       iv_scope = '2'
*       iv_x_kunnr   = SPACE
      importing
        ES_ERROR = data(ERR_LOCK).

    call method CMD_EI_API=>MAINTAIN_BAPI
      exporting
        IV_TEST_RUN              = SPACE
        IV_COLLECT_MESSAGES      = 'X'
        IS_MASTER_DATA           = LS_MASTER_DATA
      importing
        ES_MASTER_DATA_CORRECT   = data(LS_MASTER_DATA_CORRECT)
        ES_MESSAGE_CORRECT       = data(LS_MESSAGE_CORRECT)
        ES_MASTER_DATA_DEFECTIVE = data(LS_MASTER_DATA_DEFECTIVE)
        ES_MESSAGE_DEFECTIVE     = data(LS_MESSAGE_DEFECTIVE).

    if LS_MESSAGE_DEFECTIVE-IS_ERROR = 'X'.
      read table LS_MESSAGE_DEFECTIVE-MESSAGES into data(LS_MSG) with key TYPE = 'E'.
      if SY-SUBRC = 0.
        t_Ret[] = LS_MESSAGE_DEFECTIVE-MESSAGES[].
        rollback work.
      endif.

    else.
      call function 'BAPI_TRANSACTION_COMMIT'
        exporting
          WAIT = 'X'.

    endif.

    call method CMD_EI_API=>UNLOCK
      exporting
        IV_KUNNR = |{ I_KUNNR alpha = in }|
*       iv_mode_kna1 = 'E'
*       iv_mandt = SY-MANDT
*       iv_x_kunnr   = SPACE
*       iv_scope = '3'
*       iv_synchron  = SPACE
*       iv_collect   = ' '
      importing
        ES_ERROR = data(ERR_UNLOCK).

  endmethod.


  method TREE_TO_TABLE_COLUMN_SETTING.

    try.
        data(LR_COLS) = IO_TREE->GET_COLUMNS( ).
*        data(LR_COL) = cast CL_SALV_COLUMN_TREE( LR_COLS->GET_COLUMN( 'JAN' ) ).
        data(LT_COLUMN_REF) = LR_COLS->GET( ).

        loop at LT_COLUMN_REF  into data(LS_COL_REF).
          data(COLHEAD_S) = LS_COL_REF-R_COLUMN->GET_SHORT_TEXT( ).
          data(COLHEAD_M) = LS_COL_REF-R_COLUMN->GET_MEDIUM_TEXT( ).
          data(COLHEAD_L) = LS_COL_REF-R_COLUMN->GET_LONG_TEXT( ).
          data(COL_VIS)   = LS_COL_REF-R_COLUMN->IS_VISIBLE( ).

          call method ZCL_FUNCTIONS_GLOBAL=>CHANGE_COLUMN_HEADING
            exporting
              I_COLUMNAME   = LS_COL_REF-COLUMNNAME
              I_TEXT_SHORT  = COLHEAD_S
              I_TEXT_MEDIUM = COLHEAD_M
              I_TEXT_LONG   = COLHEAD_L
              I_VISIBLE     = COL_VIS
            changing
              C_TABLE       = C_TABLE.
        endloop.
      catch CX_SALV_NOT_FOUND.
    endtry.

  endmethod.


  METHOD send_email.


    TRY.
        DATA(send_request) = cl_bcs=>create_persistent( ).

        DATA(document) = cl_document_bcs=>create_document(
                                      i_type = 'HTM'
                                      i_text = body
                                      i_subject = subject ).

        IF t_attachments[] IS NOT INITIAL.
          LOOP AT t_attachments INTO DATA(ls_atta).
            CALL METHOD document->add_attachment
              EXPORTING
                i_attachment_type    = ls_atta-type
                i_attachment_subject = ls_atta-title
                i_attachment_size    = ls_atta-length
                i_att_content_hex    = ls_atta-context_hex.
          ENDLOOP.

        ENDIF.

        CALL METHOD send_request->set_document( document ).

        LOOP AT t_recipients INTO DATA(ls_recp).
          DATA(recipient) = cl_cam_address_bcs=>create_internet_address( ls_recp ).

          CALL METHOD send_request->add_recipient
            EXPORTING
              i_recipient = recipient
              i_express   = 'X'.
        ENDLOOP.

        IF t_cc[] IS NOT INITIAL.
          LOOP AT t_cc INTO DATA(ls_cc).
            recipient = cl_cam_address_bcs=>create_internet_address( ls_cc ).

            CALL METHOD send_request->add_recipient
              EXPORTING
                i_recipient = recipient
                i_express   = 'X'
                i_copy      = 'X'.
          ENDLOOP.
        ENDIF.

        IF t_bcc[] IS NOT INITIAL.
          LOOP AT t_bcc INTO DATA(ls_bcc).
            recipient = cl_cam_address_bcs=>create_internet_address( ls_bcc ).

            CALL METHOD send_request->add_recipient
              EXPORTING
                i_recipient = recipient
                i_express   = 'X'
                i_blind_copy      = 'X'.
          ENDLOOP.
        ENDIF.

        IF t_saprecip[] IS NOT INITIAL.
          LOOP AT t_saprecip INTO DATA(ls_saprec).
            DATA(sap_recip) = CL_SAPUSER_BCS=>create( I_USER = ls_saprec ).
            CALL METHOD send_request->add_recipient
              EXPORTING
                i_recipient = sap_recip
                .
          ENDLOOP.
        ENDIF.

        DATA(sender) = cl_cam_address_bcs=>create_internet_address( sender ).

        send_request->set_sender( EXPORTING i_sender = sender ).

        CALL METHOD send_request->set_send_immediately
          EXPORTING
            i_send_immediately = 'X'.

        CALL METHOD send_request->send
          EXPORTING
            i_with_error_screen = 'X' "SPACE
          RECEIVING
            result              = DATA(lv_sent_to_all).

        IF lv_sent_to_all = 'X'.
*          MESSAGE 'Email sent succesfully' TYPE 'S'.
        ELSEIF lv_sent_to_all IS INITIAL.
*          MESSAGE 'Email not sent' TYPE 'S'. " DISPLAY LIKE 'E'.
        ENDIF.

        CALL METHOD cl_system_transaction_state=>get_in_update_task
          RECEIVING
            in_update_task = DATA(in_update_task)
            .
        IF in_update_task NE 1.
          COMMIT WORK.
        ENDIF.


      CATCH cx_document_bcs.
      CATCH cx_send_req_bcs.
      CATCH cx_address_bcs.
    ENDTRY.

  ENDMETHOD.


  METHOD pnl_column_setting.

    DATA(colname) = VALUE lvc_fname( ).
    DATA(colname2) = VALUE lvc_fname( ).

    DO 13 TIMES .

      CASE sy-index.
        WHEN '1'.
          colname = 'JAN'.
          colname2 = 'JANC'.
        WHEN '2'.
          colname = 'FEB'.
          colname2 = 'FEBC'.
        WHEN '3'.
          colname = 'MAR'.
          colname2 = 'MARC'.
        WHEN '4'.
          colname = 'APR'.
          colname2 = 'APRC'.
        WHEN '5'.
          colname = 'MAY'.
          colname2 = 'MAYC'.
        WHEN '6'.
          colname = 'JUN'.
          colname2 = 'JUNC'.
        WHEN '7'.
          colname = 'JUL'.
          colname2 = 'JULC'.
        WHEN '8'.
          colname = 'AUG'.
          colname2 = 'AUGC'.
        WHEN '9'.
          colname = 'SEP'.
          colname2 = 'SEPC'.
        WHEN '10'.
          colname = 'OCT'.
          colname2 = 'OCTC'.
        WHEN '11'.
          colname = 'NOV'.
          colname2 = 'NOVC'.
        WHEN '12'.
          colname = 'DEC'.
          colname2 = 'DECC'.
      ENDCASE.

      DATA(ls_period) = itr_period[ 1 ].
      IF sy-index >= ls_period-low AND sy-index <= ls_period-high.
        DATA(lv_visible) = abap_true. " Within range: Visible
      ELSE.
        lv_visible = abap_false. " Outside range: Hidden
      ENDIF.

      DATA(colhead) = colname && i_month_head_sub_string.
      DATA(colhead2) = colname && i_month_head_comp_sub_string.
      CALL METHOD zcl_functions_global=>change_column_heading
        EXPORTING
          i_columname   = colname
          i_text_short  = CONV scrtext_s( colhead )
          i_text_medium = CONV scrtext_m( colhead )
          i_text_long   = CONV scrtext_l( colhead )
          i_visible     = lv_visible
        CHANGING
          c_table       = c_table.

      ls_period = itr_period_comparison[ 1 ].
      IF sy-index >= ls_period-low AND sy-index <= ls_period-high.
        lv_visible = abap_true. " Within range: Visible
      ELSE.
        lv_visible = abap_false. " Outside range: Hidden
      ENDIF.

      CALL METHOD zcl_functions_global=>change_column_heading
        EXPORTING
          i_columname   = colname2
          i_text_short  = CONV scrtext_s( colhead2 )
          i_text_medium = CONV scrtext_m( colhead2 )
          i_text_long   = CONV scrtext_l( colhead2 )
          i_visible     = lv_visible
        CHANGING
          c_table       = c_table.

    ENDDO.

    colname = 'ACTUALS_YTD'.
    colhead = 'Total' && i_month_head_sub_string..
    CALL METHOD zcl_functions_global=>change_column_heading
      EXPORTING
        i_columname   = colname
        i_text_short  = CONV scrtext_s( colhead )
        i_text_medium = CONV scrtext_m( colhead )
        i_text_long   = CONV scrtext_l( colhead )
      CHANGING
        c_table       = c_table.

    colname = 'ACTUALS_YTDC'.
    colhead = 'Total' && i_month_head_comp_sub_string.
    CALL METHOD zcl_functions_global=>change_column_heading
      EXPORTING
        i_columname   = colname
        i_text_short  = CONV scrtext_s( colhead )
        i_text_medium = CONV scrtext_m( colhead )
        i_text_long   = CONV scrtext_l( colhead )
      CHANGING
        c_table       = c_table.

  ENDMETHOD.


  METHOD get_column_names.



    DATA lt_dd04 TYPE TABLE OF dd04t.
    DATA(lo_columns) = mo_salv->get_columns( ).

    LOOP AT mt_name_dataelement ASSIGNING FIELD-SYMBOL(<ls_name_dataelement>).
      TRY.
          DATA(lo_column) = lo_columns->get_column( columnname = <ls_name_dataelement>-name ).
        CATCH cx_salv_not_found.
      ENDTRY.

*      DATA(lv_roll_name) = CONV dd04l-rollname( <ls_name_dataelement>-dt_name ).
      DATA(lv_roll_name) = <ls_name_dataelement>-dt_name.
      CALL FUNCTION 'DD_DTEL_GET'
        EXPORTING
          langu         = sy-langu
          roll_name     = lv_roll_name
        TABLES
          dd04t_tab_n   = lt_dd04
        EXCEPTIONS
          illegal_value = 1
          OTHERS        = 2.
      IF sy-subrc = 0.
        lo_column->set_long_text( value = lt_dd04[ 1 ]-scrtext_l ).
        lo_column->set_medium_text( value = lt_dd04[ 1 ]-scrtext_m ).
        lo_column->set_short_text( value = lt_dd04[ 1 ]-scrtext_s ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.


  METHOD fill_data_table.



    FIELD-SYMBOLS: <data>      TYPE ANY TABLE,
                   <data_line> TYPE any.

    ASSIGN mt_data->* TO <data>.
    ASSIGN ms_data->* TO <data_line>.

    LOOP AT mt_excel_data ASSIGNING FIELD-SYMBOL(<excel_data_line>) WHERE row >= mv_first_data_row.
      ASSIGN COMPONENT mt_excel_data[ row = mv_names_row col = <excel_data_line>-col ]-value OF STRUCTURE <data_line> TO FIELD-SYMBOL(<cell>).
      IF sy-subrc = 0.
        <cell> = <excel_data_line>-value.
      ENDIF.
      AT END OF row.
        INSERT <data_line> INTO TABLE <data>.
        CLEAR <data_line>.
      ENDAT.
    ENDLOOP.

  ENDMETHOD.


  METHOD display.


    FIELD-SYMBOLS <lt_table> TYPE ANY TABLE.

    ASSIGN mt_data->* TO <lt_table>.

    TRY.
        cl_salv_table=>factory(
          IMPORTING
            r_salv_table = mo_salv
          CHANGING
            t_table      = <lt_table> ).
      CATCH cx_salv_msg.

    ENDTRY.

    me->get_column_names( ).
    mo_salv->display( ).

  ENDMETHOD.


  METHOD create_bp.



    DATA: lt_Ret TYPE bapiret2_t.
    CALL FUNCTION 'BAPI_BUPA_CREATE_FROM_DATA'
      EXPORTING
*       BUSINESSPARTNEREXTERN   =
        partnercategory         = bp_category
        partnergroup            = bp_group
        centraldata             = i_centraldata
        centraldataperson       = i_centraldataperson
        centraldataorganization = i_centraldataorg
        centraldatagroup        = i_centraldatagroup
        addressdata             = i_addressdata
*       DUPLICATE_MESSAGE_TYPE  =
*       ACCEPT_ERROR            = ' '
      IMPORTING
        businesspartner         = bp
      TABLES
        telefondata             = t_telefondata
*       FAXDATA                 =
*       TELETEXDATA             =
*       TELEXDATA               =
        e_maildata              = t_emaildata
*       RMLADDRESSDATA          =
*       X400ADDRESSDATA         =
*       RFCADDRESSDATA          =
*       PRTADDRESSDATA          =
*       SSFADDRESSDATA          =
*       URIADDRESSDATA          =
*       PAGADDRESSDATA          =
*       ADDRESSNOTES            =
*       COMMUNICATIONNOTES      =
*       COMMUNICATIONUSAGE      =
*       TELEFONDATANONADDRESS   =
*       FAXDATANONADDRESS       =
*       TELETEXDATANONADDRESS   =
*       TELEXDATANONADDRESS     =
*       E_MAILDATANONADDRESS    =
*       RMLADDRESSDATANONADDRESS           =
*       X400ADDRESSDATANONADDRESS          =
*       RFCADDRESSDATANONADDRESS           =
*       PRTADDRESSDATANONADDRESS           =
*       SSFADDRESSDATANONADDRESS           =
*       URIADDRESSDATANONADDRESS           =
*       PAGADDRESSDATANONADDRESS           =
*       COMMUNICATIONNOTESNONADDRESS       =
*       COMMUNICATIONUSAGENONADDRESS       =
        return                  = lt_ret
*       ADDRESSDUPLICATES       =
      .

    IF line_exists( lt_ret[ type = 'E' ] ).
      APPEND LINES OF lt_ret TO t_ret.
    ENDIF.
    IF bp IS NOT INITIAL.
      CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
        EXPORTING
          wait = 'X'
*       IMPORTING
*         RETURN        =
        .

      WAIT UP TO 2 SECONDS.

      IF t_role[] IS NOT INITIAL.
        LOOP AT t_role INTO DATA(ls_role).
          CLEAR: lt_ret[].
          CALL FUNCTION 'BAPI_BUPA_ROLE_ADD_2'
            EXPORTING
              businesspartner     = bp
*             BUSINESSPARTNERROLECATEGORY       =
*             ALL_BUSINESSPARTNERROLES          = ' '
              businesspartnerrole = ls_role-role
*             DIFFERENTIATIONTYPEVALUE          =
              validfromdate       = ls_role-valid_from
*             VALIDUNTILDATE      = '99991231'
            TABLES
              return              = lt_ret.

          IF line_exists( lt_ret[ type = 'E' ] ).
            APPEND LINES OF lt_ret TO t_ret.
          ELSE.
            CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
              EXPORTING
                wait = 'X'.

          ENDIF.

        ENDLOOP.
      ENDIF.
    ENDIF.

  ENDMETHOD.


  METHOD convert_tree_to_xlsx_save.

    DATA: l_level     TYPE i,
          lr_data     TYPE REF TO data,
          lt_table    TYPE REF TO data,
          lv_xlsx     TYPE xstring,
          lv_levels   TYPE string,
          lv_maxlevel TYPE i
*                        lr_xlrow       type ref to if_ixml_element
          .

    FIELD-SYMBOLS: <data>  TYPE any,
                   <table> TYPE STANDARD TABLE,
                   <str>   TYPE any.

    CONSTANTS:lc_xlspace     TYPE c VALUE '　'.

    TRY.
        IF ir_tree IS NOT INITIAL.
          DATA(lt_nodes) = ir_tree->get_nodes( )->get_all_nodes( ).

          LOOP AT lt_nodes INTO DATA(ls_node).
            DATA(lr_node) = ls_node-node.

            CLEAR l_level.
            DO.
              TRY.
                  lr_node = lr_node->get_parent( ).
                  ADD 1 TO l_level.
                CATCH cx_salv_msg.
                  EXIT.
              ENDTRY.
            ENDDO.

            lr_data = ls_node-node->get_data_row( ).
            ASSIGN lr_data->* TO <data>.
            IF <table> IS NOT ASSIGNED.
              CREATE DATA lt_table LIKE STANDARD TABLE OF <data>.
              ASSIGN lt_table->* TO <table>.
            ENDIF.

            ASSIGN COMPONENT 1 OF STRUCTURE <data> TO <str>.
            SUBTRACT 1 FROM l_level.
            DO l_level TIMES.
**              CONCATENATE lc_xlspace <str> INTO <str>.
            ENDDO.

            APPEND <data> TO <table>.
          ENDLOOP.

          cl_salv_table=>factory(
            IMPORTING
              r_salv_table = DATA(lr_table)
            CHANGING
              t_table = <table> ).
        ENDIF.

        IF ir_table IS NOT INITIAL.
          lr_table = ir_table.
        ENDIF.

        """--- Convert Column Heading
        """"-- changed to dynamic setting for all
        call method ZCL_FUNCTIONS_GLOBAL=>TREE_TO_TABLE_COLUMN_SETTING
          exporting
            IO_TREE = ir_tree
          CHANGING
            C_TABLE = lr_table
            .

**        IF i_cprog = 'ZFI_FS_REPORT'.
**          IF lr_table IS BOUND.
**            IF i_rpt_type = 'PNL'.
**              CALL METHOD zcl_functions_global=>pnl_column_setting
**                EXPORTING
**                  i_month_head_sub_string      = i_colheading
**                  i_month_head_comp_sub_string = i_colheading_comparison
**                  itr_period                   = itr_period
**                  itr_period_comparison        = itr_period_comparison
**                  i_tree                       = ir_tree
**                CHANGING
**                  c_table                      = lr_table.
**            ENDIF.
**            IF i_rpt_type = 'BAL'.
**              CALL METHOD zcl_functions_global=>bal_column_setting
**                EXPORTING
**                  i_month_head_sub_string      = i_colheading
**                  i_month_head_comp_sub_string = i_colheading_comparison
**                  itr_period                   = itr_period
**                  itr_period_comparison        = itr_period_comparison
**                CHANGING
**                  c_table                      = lr_table.
**
**            ENDIF.
**
**          ENDIF.
**
**          ELSEIF i_cprog = 'ZFI_VENDOR_AGING_RPT'.
**            call method ZCL_FUNCTIONS_GLOBAL=>VENDOR_AGING_COLUMN_SETTING
**              changing
**                C_TABLE = lr_table
**                .
**
**
**        ENDIF.

        lv_xlsx = lr_table->to_xml( if_salv_bs_xml=>c_type_xlsx ).

        DATA(lr_zip) = NEW cl_abap_zip( ).
        lr_zip->load( lv_xlsx ).
        lr_zip->get( EXPORTING name = 'xl/worksheets/sheet1.xml'
                     IMPORTING content = DATA(lv_file) ).

        DATA(lr_file) = NEW cl_xml_document( ).
        lr_file->parse_xstring( lv_file ).

        DATA(lr_xlnode) = lr_file->find_node( 'sheetData' ).
        DATA(lr_xlrows) = lr_xlnode->get_children( ).

        DO lr_xlrows->get_length( ) TIMES.
          DATA(lv_tabix) = sy-tabix + 1.
          DATA(lr_xlrow) = CAST  if_ixml_element( lr_xlrows->get_item( lv_tabix ) ).

          READ TABLE lt_nodes INTO ls_node INDEX lv_tabix.
          IF sy-subrc = 0.
            lr_node = ls_node-node.

            CLEAR l_level.
            DO.
              TRY.
                  lr_node = lr_node->get_parent( ).
                  ADD 1 TO l_level.
                CATCH cx_salv_msg.
                  EXIT.
              ENDTRY.
            ENDDO.

            SUBTRACT 1 FROM l_level.
            IF l_level NE 0.
              lv_levels =  l_level .
              IF l_level > lv_maxlevel.
                lv_maxlevel = l_level.
              ENDIF.
              CONDENSE lv_levels.

              lr_xlrow->set_attribute( name = 'outlineLevel' value = lv_levels ).
              lr_xlrow->set_attribute( name = 'hidden' value = 'true' ).
            ENDIF.
          ENDIF.
        ENDDO.

        lv_levels = lv_maxlevel.
        CONDENSE lv_levels.
        DATA(lr_xlformat) = CAST if_ixml_element( lr_file->find_node( 'sheetFormatPr' ) ).
        lr_xlformat->set_attribute( name = 'outlineLevelRow' value = lv_levels ).

        DATA(lr_xlworksheet) = CAST if_ixml_element( lr_file->find_node( 'worksheet' ) ).
        DATA(lr_xldimension) = CAST if_ixml_node( lr_file->find_node( 'dimension' ) ).
        DATA(lr_xlsheetpr) = cl_ixml=>create( )->create_document( )->create_element( name = 'sheetPr' ).
        DATA(lr_xloutlinepr) = cl_ixml=>create( )->create_document( )->create_element( name = 'outlinePr' ).
        lr_xlsheetpr->if_ixml_node~append_child( lr_xloutlinepr ).
        lr_xloutlinepr->set_attribute( name = 'summaryBelow' value = 'false' ).
        lr_xlworksheet->if_ixml_node~insert_child( new_child = lr_xlsheetpr ref_child = lr_xldimension ).

*Create Xstring file for the XML, and add it to Excel Zip file
        lr_file->render_2_xstring( IMPORTING stream = lv_file ).
        lr_zip->delete( EXPORTING name = 'xl/worksheets/sheet1.xml' ).
        lr_zip->add( EXPORTING name = 'xl/worksheets/sheet1.xml'
        content = lv_file ).

        lv_xlsx = lr_zip->save( ).

        DATA: filename TYPE string,
              path     TYPE string,
              fullpath TYPE string.
        CALL METHOD cl_gui_frontend_services=>file_save_dialog
          EXPORTING
            window_title              = 'Select File Name/Path'
*           default_extension         =
*           default_file_name         =
*           with_encoding             =
*           file_filter               =
*           initial_directory         =
*           prompt_on_overwrite       = 'X'
          CHANGING
            filename                  = filename
            path                      = path
            fullpath                  = fullpath
*           user_action               =
*           file_encoding             =
          EXCEPTIONS
            cntl_error                = 1
            error_no_gui              = 2
            not_supported_by_gui      = 3
            invalid_default_file_name = 4
            OTHERS                    = 5.
        IF sy-subrc <> 0.
*             Implement suitable error handling here
        ENDIF.


        DATA lt_xstring TYPE TABLE OF x255.
        CALL METHOD cl_swf_utl_convert_xstring=>xstring_to_table
          EXPORTING
            i_stream = CONV xstring( lv_xlsx )
          IMPORTING
            e_table  = lt_xstring
          EXCEPTIONS
            OTHERS   = 3.

        DATA(lv_size) = xstrlen( lv_xlsx ).

        IF lt_xstring[] IS NOT INITIAL.
          CALL METHOD cl_gui_frontend_services=>gui_download
            EXPORTING
              bin_filesize            = lv_size
              filename                = fullpath && '.xlsx'
              filetype                = 'BIN' "'ASC'
*             append                  = SPACE
*             write_field_separator   = SPACE
*             header                  = '00'
*             trunc_trailing_blanks   = SPACE
*             write_lf                = 'X'
*             col_select              = SPACE
*             col_select_mask         = SPACE
*             dat_mode                = SPACE
*             confirm_overwrite       = SPACE
*             no_auth_check           = SPACE
*             codepage                = SPACE
*             ignore_cerr             = ABAP_TRUE
*             replacement             = '#'
*             write_bom               = SPACE
*             trunc_trailing_blanks_eol = 'X'
*             wk1_n_format            = SPACE
*             wk1_n_size              = SPACE
*             wk1_t_format            = SPACE
*             wk1_t_size              = SPACE
*             show_transfer_status    = 'X'
*             fieldnames              =
*             write_lf_after_last_line  = 'X'
*             virus_scan_profile      = '/SCET/GUI_DOWNLOAD'
*                IMPORTING
*             filelength              =
            CHANGING
              data_tab                = lt_xstring
            EXCEPTIONS
              file_write_error        = 1
              no_batch                = 2
              gui_refuse_filetransfer = 3
              invalid_type            = 4
              no_authority            = 5
              unknown_error           = 6
              header_not_allowed      = 7
              separator_not_allowed   = 8
              filesize_not_allowed    = 9
              header_too_long         = 10
              dp_error_create         = 11
              dp_error_send           = 12
              dp_error_write          = 13
              unknown_dp_error        = 14
              access_denied           = 15
              dp_out_of_memory        = 16
              disk_full               = 17
              dp_timeout              = 18
              file_not_found          = 19
              dataprovider_exception  = 20
              control_flush_error     = 21
              not_supported_by_gui    = 22
              error_no_gui            = 23
              OTHERS                  = 24.
          IF sy-subrc <> 0.
*               Implement suitable error handling here
          ENDIF.

        ENDIF.

      CATCH cx_salv_msg cx_salv_error.

    ENDTRY.

  ENDMETHOD.


method CONVERT_TREE2XLSX_ABAP2XLSX.
  " --- abap2xlsx Data Declarations ---
  data:
    LO_WRITER            type ref to ZIF_EXCEL_WRITER.

  " --- Existing Logic Variables ---
  data:
    L_LEVEL    type I,
    FILENAME   type STRING,
    PATH       type STRING,
    FULLPATH   type STRING,
    LV_SIZE    type I,
    LT_XSTRING type table of X255.

  " --- Outlining Stack Logic ---
  types: begin of TY_OUTLINE_STACK,
           LEVEL     type I,
           START_ROW type I,
         end of TY_OUTLINE_STACK.
  data: LT_OUTLINE_STACK type table of TY_OUTLINE_STACK,
        LS_OUTLINE_STACK type TY_OUTLINE_STACK,
        LV_PREV_LEVEL    type I value 0.

  " Cache for styles
  types: begin of TY_STYLE_CACHE,
           COLOR_NAME type STRING,
           GUID       type ZEXCEL_CELL_STYLE,
         end of TY_STYLE_CACHE.
  data: LT_STYLE_CACHE type table of TY_STYLE_CACHE.

  " Width Tracker Table
  types: begin of TY_COL_WIDTH,
           COL_INDEX type I,
           MAX_LEN   type I,
         end of TY_COL_WIDTH.
  data: LT_COL_WIDTHS type table of TY_COL_WIDTH.

  field-symbols:<DATA>      type ANY,
                <FIELD>     type ANY,
                <ABBR_TEXT> type ANY.

  constants: LC_XLSPACE type C value '　'.

  try.
      if IR_TREE is initial.
        return.
      endif.

      if not I_RPT_TYPE is initial.
        select * from ZFI_RPT_LAYO where RPT_TYPE = @I_RPT_TYPE into table @data(LT_ABBR_COLOR).
      endif.

      " 1. Initialize Excel and Worksheet
      data(LO_EXCEL) = new ZCL_EXCEL( ).
      data(LO_WORKSHEET) = LO_EXCEL->GET_ACTIVE_WORKSHEET( ).
      LO_WORKSHEET->SET_TITLE( 'Report' ).

      " 2. Define Styles with Numeric Formatting
      " Create a default numeric style (Comma separated, 2 decimals)
      data(LO_STYLE_NUM) = LO_EXCEL->ADD_NEW_STYLE( ).
      LO_STYLE_NUM->NUMBER_FORMAT->FORMAT_CODE = '#,##0.00'.
      data(LV_STYLE_NUM_GUID) = LO_STYLE_NUM->GET_GUID( ).

      "" 2.1 row coloring
      loop at LT_ABBR_COLOR into data(LS_ABBR).
        read table LT_STYLE_CACHE into data(LS_STYLE_CACHE) with key COLOR_NAME = LS_ABBR-COLOR_CODE.
        if SY-SUBRC <> 0.
          data(LO_STYLE) = LO_EXCEL->ADD_NEW_STYLE( ).
          LO_STYLE->FILL->FILLTYPE = ZCL_EXCEL_STYLE_FILL=>C_FILL_SOLID.
          " Apply standard numeric format to colored styles as well
          LO_STYLE->NUMBER_FORMAT->FORMAT_CODE = '#,##0.00'.

          case LS_ABBR-COLOR_CODE.
            when 'YELLOW'.     LO_STYLE->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_YELLOW.
            when 'RED'.        LO_STYLE->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_RED.
            when 'GREEN'.      LO_STYLE->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_GREEN.
            when 'BLUE'.       LO_STYLE->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_BLUE.
            when 'SKYBLUE'.    LO_STYLE->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_SKYBLUE.    LO_STYLE->FONT->BOLD = ABAP_TRUE.
            when 'SANDYBROWN'. LO_STYLE->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_SANDYBROWN. LO_STYLE->FONT->BOLD = ABAP_TRUE.
            when others.       LO_STYLE->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_WHITE.
          endcase.

          LS_STYLE_CACHE-COLOR_NAME = LS_ABBR-COLOR_CODE.
          LS_STYLE_CACHE-GUID       = LO_STYLE->GET_GUID( ).
          append LS_STYLE_CACHE to LT_STYLE_CACHE.
        endif.
      endloop.

      " 3. Generate Headers
      data(LO_COLUMNS) = IR_TREE->GET_COLUMNS( ).
      data(LT_COLUMN_REF) = LO_COLUMNS->GET( ).

      data(LO_STYLE_HEADER) = LO_EXCEL->ADD_NEW_STYLE( ).
      LO_STYLE_HEADER->FONT->BOLD = ABAP_TRUE.
      LO_STYLE_HEADER->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_DARKBLUE.
      data(L_HEADER_GUID) = LO_STYLE_HEADER->GET_GUID( ).

      data(LV_COL) = 1.
      data(LV_ROW) = 1.
      loop at LT_COLUMN_REF into data(LS_COL_REF).
        if LS_COL_REF-R_COLUMN->IS_VISIBLE( ) = ABAP_TRUE.
          LO_WORKSHEET->SET_CELL( IP_COLUMN = LV_COL
                                  IP_ROW    = LV_ROW
                                  IP_VALUE  = LS_COL_REF-R_COLUMN->GET_LONG_TEXT( )
                                  IP_STYLE  = L_HEADER_GUID ).

          append value #( COL_INDEX = LV_COL MAX_LEN = STRLEN( LS_COL_REF-R_COLUMN->GET_LONG_TEXT( ) ) ) to LT_COL_WIDTHS.
          add 1 to LV_COL.
        endif.
      endloop.

      " 4. Process Tree Nodes and Data
      data(LT_NODES) = IR_TREE->GET_NODES( )->GET_ALL_NODES( ).

      loop at LT_NODES into data(LS_NODE).
        add 1 to LV_ROW.
        data(LR_NODE) = LS_NODE-NODE.

        " Hierarchy Level calculation
        clear L_LEVEL.
        data(LR_TEMP_NODE) = LR_NODE.
        do.
          try.
              LR_TEMP_NODE = LR_TEMP_NODE->GET_PARENT( ).
              if LR_TEMP_NODE is bound. add 1 to L_LEVEL. else. exit. endif.
            catch CX_SALV_MSG.
              exit.
          endtry.
        enddo.

        " Outlining Logic
        if L_LEVEL > LV_PREV_LEVEL.
          LS_OUTLINE_STACK-LEVEL = L_LEVEL. LS_OUTLINE_STACK-START_ROW = LV_ROW.
          append LS_OUTLINE_STACK to LT_OUTLINE_STACK.
        elseif L_LEVEL < LV_PREV_LEVEL.
          loop at LT_OUTLINE_STACK into LS_OUTLINE_STACK where LEVEL > L_LEVEL.
            LO_WORKSHEET->SET_ROW_OUTLINE( IV_ROW_FROM = LS_OUTLINE_STACK-START_ROW
                                           IV_ROW_TO   = LV_ROW - 1
                                           IV_COLLAPSED = ABAP_TRUE ).
            delete LT_OUTLINE_STACK where LEVEL = LS_OUTLINE_STACK-LEVEL.
          endloop.
        endif.
        LV_PREV_LEVEL = L_LEVEL.

        data(LR_DATA) = LR_NODE->GET_DATA_ROW( ).
        assign LR_DATA->* to <DATA>.

        " Dynamic Row Style
        data(LV_CURRENT_STYLE_GUID) = value ZEXCEL_CELL_STYLE( ).
        assign component 'ABBR' of structure <DATA> to field-symbol(<ABBR>).
        if <ABBR> is assigned.
          read table LT_ABBR_COLOR into data(LS_MATCH) with key ABBR = <ABBR>.
          if SY-SUBRC = 0.
            read table LT_STYLE_CACHE into data(LS_CACHE) with key COLOR_NAME = LS_MATCH-COLOR_CODE.
            if SY-SUBRC = 0.
              LV_CURRENT_STYLE_GUID = LS_CACHE-GUID.
            endif.
          endif.
        endif.

        " 5. Write columns and handle NUMERIC formatting
        LV_COL = 1.
        loop at LT_COLUMN_REF into LS_COL_REF.
          if LS_COL_REF-R_COLUMN->IS_VISIBLE( ) = ABAP_TRUE.
            assign component LS_COL_REF-COLUMNNAME of structure <DATA> to <FIELD>.
            if <FIELD> is assigned.

              " Identify if the field is numeric (amount/quantity)
              data(LO_TYPEDESCR) = CL_ABAP_TYPEDESCR=>DESCRIBE_BY_DATA( <FIELD> ).
              data(LV_IS_NUMERIC) = ABAP_FALSE.
              if LO_TYPEDESCR->TYPE_KIND co 'PIF'. " P=Packed(Curr/Quan), I=Integer, F=Float
                LV_IS_NUMERIC = ABAP_TRUE.
              endif.

              data(LV_VALUE) = conv STRING( <FIELD> ).

              " Fix Minus Sign (Move from Right to Left)
              if LV_VALUE cp '*-'.
                shift LV_VALUE by 1 places right circular.
                condense LV_VALUE.
              endif.

              " If Numeric, pass to Excel as a Number object
              if LV_IS_NUMERIC = ABAP_TRUE.
                data(LV_NUM_VAL) = conv DECFLOAT34( LV_VALUE ).

                " If no color style exists, use the default numeric style
                data(LV_FINAL_STYLE) = cond #( when LV_CURRENT_STYLE_GUID is initial
                                               then LV_STYLE_NUM_GUID
                                               else LV_CURRENT_STYLE_GUID ).

                LO_WORKSHEET->SET_CELL( IP_COLUMN = LV_COL
                                        IP_ROW    = LV_ROW
                                        IP_VALUE  = LV_NUM_VAL
                                        IP_STYLE  = LV_FINAL_STYLE ).
              else.
                " Handle Text Indentation for the first column
                if LV_COL = 1 and L_LEVEL > 0.
                  do L_LEVEL times. LV_VALUE = LC_XLSPACE && LV_VALUE. enddo.
                endif.

                LO_WORKSHEET->SET_CELL( IP_COLUMN = LV_COL
                                        IP_ROW    = LV_ROW
                                        IP_VALUE  = LV_VALUE
                                        IP_STYLE  = LV_CURRENT_STYLE_GUID ).
              endif.

              " Update Max Width Tracker
              read table LT_COL_WIDTHS assigning field-symbol(<LS_W>) with key COL_INDEX = LV_COL.
              if SY-SUBRC = 0.
                data(LV_ACTUAL_LEN) = STRLEN( LV_VALUE ).
                if LV_CURRENT_STYLE_GUID is not initial. LV_ACTUAL_LEN = LV_ACTUAL_LEN + 2. endif.
                if LV_ACTUAL_LEN > <LS_W>-MAX_LEN. <LS_W>-MAX_LEN = LV_ACTUAL_LEN. endif.
              endif.
            endif.
            add 1 to LV_COL.
          endif.
        endloop.
        clear: LV_CURRENT_STYLE_GUID.
      endloop.

      " 6. Apply Calculated Widths
      loop at LT_COL_WIDTHS into data(LS_COL_WIDTH).
        LO_WORKSHEET->GET_COLUMN( LS_COL_WIDTH-COL_INDEX )->SET_WIDTH( LS_COL_WIDTH-MAX_LEN + 5 ).
      endloop.

      " 7. Generate and Download
      create object LO_WRITER type ZCL_EXCEL_WRITER_2007.
      data(LV_XLSX) = LO_WRITER->WRITE_FILE( LO_EXCEL ).

      call method CL_GUI_FRONTEND_SERVICES=>FILE_SAVE_DIALOG
        exporting
          WINDOW_TITLE      = 'Select File'
          DEFAULT_EXTENSION = 'xlsx'
        changing
          FILENAME          = FILENAME
          PATH              = PATH
          FULLPATH          = FULLPATH
        exceptions
          others            = 5.

      if SY-SUBRC = 0 and FULLPATH is not initial.
        call method CL_SWF_UTL_CONVERT_XSTRING=>XSTRING_TO_TABLE
          exporting
            I_STREAM = LV_XLSX
          importing
            E_TABLE  = LT_XSTRING.

        call method CL_GUI_FRONTEND_SERVICES=>GUI_DOWNLOAD
          exporting
            BIN_FILESIZE = XSTRLEN( LV_XLSX )
            FILENAME     = FULLPATH
            FILETYPE     = 'BIN'
          changing
            DATA_TAB     = LT_XSTRING
          exceptions
            others       = 24.
      endif.

    catch CX_SALV_MSG CX_SALV_ERROR ZCX_EXCEL.
  endtry.


**  method CONVERT_TREE2XLSX_ABAP2XLSX.
**    " --- abap2xlsx Data Declarations ---
**    data:
***          LO_EXCEL             type ref to ZCL_EXCEL,
***          LO_WORKSHEET         type ref to ZCL_EXCEL_WORKSHEET,
**      LO_STYLE_YELLOW      type ref to ZCL_EXCEL_STYLE,
**      LO_STYLE_RED         type ref to ZCL_EXCEL_STYLE,
**      LV_STYLE_YELLOW_GUID type ZEXCEL_CELL_STYLE, "ZEXCEL_STYLE_GUID,
**      LV_STYLE_RED_GUID    type ZEXCEL_CELL_STYLE, "ZEXCEL_STYLE_GUID,
**      LO_WRITER            type ref to ZIF_EXCEL_WRITER. "IF_ZEXCEL_WRITER.
**
**    " --- Existing Logic Variables ---
**    data:
***          LT_NODES   type SALV_T_NODES_AND_ITEM,
**      LR_DATA    type ref to DATA,
**      LV_ROW     type I value 1, " Start from first row for headers
**      LV_COL     type I,
**      L_LEVEL    type I,
**      LV_XLSX    type XSTRING,
**      FILENAME   type STRING,
**      PATH       type STRING,
**      FULLPATH   type STRING,
**      LV_SIZE    type I,
**      LT_XSTRING type table of X255.
**
**    " --- Outlining Stack Logic ---
**    types: begin of TY_OUTLINE_STACK,
**             LEVEL     type I,
**             START_ROW type I,
**           end of TY_OUTLINE_STACK.
**    data: LT_OUTLINE_STACK type table of TY_OUTLINE_STACK,
**          LS_OUTLINE_STACK type TY_OUTLINE_STACK,
**          LV_PREV_LEVEL    type I value 0.
**
**    " Cache for styles to avoid creating redundant objects
**    types: begin of TY_STYLE_CACHE,
**             COLOR_NAME type STRING,
**             GUID       type ZEXCEL_CELL_STYLE,
**           end of TY_STYLE_CACHE.
**
**    data: LT_STYLE_CACHE type table of TY_STYLE_CACHE.
**
**    " Width Tracker Table
**    types: begin of TY_COL_WIDTH,
**             COL_INDEX type I,
**             MAX_LEN   type I,
**           end of TY_COL_WIDTH.
**    data: LT_COL_WIDTHS type table of TY_COL_WIDTH.
**
**    field-symbols:<DATA>      type ANY,
**                  <FIELD>     type ANY,
**                  <ABBR_TEXT> type ANY.
**
**    constants: LC_XLSPACE type C value '　'.
**
**    try.
**        if IR_TREE is initial.
**          return.
**        endif.
**
**        if not I_RPT_TYPE  is initial.
**          select * from ZFI_RPT_LAYO where RPT_TYPE = @I_RPT_TYPE into table @data(LT_ABBR_COLOR).
**        endif.
**
**        " 1. Initialize Excel and Worksheet
***        create object LO_EXCEL.
**        data(LO_EXCEL) = new ZCL_EXCEL( ).
**        data(LO_WORKSHEET) = LO_EXCEL->GET_ACTIVE_WORKSHEET( ).
**        LO_WORKSHEET->SET_TITLE( 'Report' ).
**
**        " 2. Define Styles
**        loop at LT_ABBR_COLOR into data(LS_ABBR).
**          read table LT_STYLE_CACHE into data(LS_STYLE_CACHE) with key COLOR_NAME = LS_ABBR-COLOR_CODE.
**          if SY-SUBRC <> 0.
**            data(LO_STYLE) = LO_EXCEL->ADD_NEW_STYLE( ).
**            LO_STYLE->FILL->FILLTYPE = ZCL_EXCEL_STYLE_FILL=>C_FILL_SOLID.
**            " Resolve Friendly Name to abap2xlsx Constant
**            case LS_ABBR-COLOR_CODE.
**              when 'YELLOW'. LO_STYLE->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_YELLOW.
**              when 'RED'.    LO_STYLE->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_RED.
**              when 'GREEN'.  LO_STYLE->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_GREEN.
**              when 'BLUE'.   LO_STYLE->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_BLUE.
**              when 'SKYBLUE'.   LO_STYLE->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_SKYBLUE. LO_STYLE->FONT->BOLD = ABAP_TRUE.
**              when 'SANDYBROWN'.   LO_STYLE->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_SANDYBROWN. LO_STYLE->FONT->BOLD = ABAP_TRUE.
**              when others.   LO_STYLE->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_WHITE. " Use as Hex
**            endcase.
**
**            LS_STYLE_CACHE-COLOR_NAME = LS_ABBR-COLOR_CODE.
**            LS_STYLE_CACHE-GUID       = LO_STYLE->GET_GUID( ).
**            append LS_STYLE_CACHE to LT_STYLE_CACHE.
**          endif.
**        endloop.
**
**        """--- not required as converted through table
****        " Yellow Style for 'Net Revenue' / 'Total Cost of Sales'
****        LO_STYLE_YELLOW                   = LO_EXCEL->ADD_NEW_STYLE( ).
****        LO_STYLE_YELLOW->FILL->FILLTYPE   = ZCL_EXCEL_STYLE_FILL=>C_FILL_SOLID.
****        LO_STYLE_YELLOW->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_YELLOW.
****        LV_STYLE_YELLOW_GUID              = LO_STYLE_YELLOW->GET_GUID( ).
****
****        " Red Style for 'Gross Revenue' / 'Zakat'
****        LO_STYLE_RED                      = LO_EXCEL->ADD_NEW_STYLE( ).
****        LO_STYLE_RED->FILL->FILLTYPE      = ZCL_EXCEL_STYLE_FILL=>C_FILL_SOLID.
****        LO_STYLE_RED->FILL->FGCOLOR-RGB   = ZCL_EXCEL_STYLE_COLOR=>C_RED.
****        LV_STYLE_RED_GUID                 = LO_STYLE_RED->GET_GUID( ).
**        """--- not required as converted through table
**
**        " 3. Generate Headers based on Tree Columns
**        data(LO_COLUMNS) = IR_TREE->GET_COLUMNS( ).
**        data(LT_COLUMN_REF) = LO_COLUMNS->GET( ).
**
**        data(LO_STYLE_HEADER) = LO_EXCEL->ADD_NEW_STYLE( ).
**        LO_STYLE_HEADER->FONT->BOLD = ABAP_TRUE.
**        LO_STYLE_HEADER->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_DARKBLUE.
**        data(L_HEADER_GUID) = LO_STYLE_HEADER->GET_GUID( ).
**
**        LV_COL = 1.
**        loop at LT_COLUMN_REF into data(LS_COL_REF).
**          if LS_COL_REF-R_COLUMN->IS_VISIBLE( ) = ABAP_TRUE.
**            LO_WORKSHEET->SET_CELL( IP_COLUMN = LV_COL
**            IP_ROW    = LV_ROW
**            IP_VALUE  = LS_COL_REF-R_COLUMN->GET_LONG_TEXT( )
**            IP_STYLE  = L_HEADER_GUID ).
**
**            " Track Header Width
**            append value #( COL_INDEX = LV_COL MAX_LEN = STRLEN( LS_COL_REF-R_COLUMN->GET_LONG_TEXT( ) ) ) to LT_COL_WIDTHS.
**
**            add 1 to LV_COL.
**          endif.
**        endloop.
**
**        " 4. Process Tree Nodes and Data
**        data(LT_NODES) = IR_TREE->GET_NODES( )->GET_ALL_NODES( ).
**
**        loop at LT_NODES into data(LS_NODE).
**          add 1 to LV_ROW.
**          data(LR_NODE) = LS_NODE-NODE.
**
**          " Calculate Level for Outlining and Indentation
**          clear L_LEVEL.
**          data(LR_TEMP_NODE) = LR_NODE.
**          do.
**            try.
**                LR_TEMP_NODE = LR_TEMP_NODE->GET_PARENT( ).
**                if LR_TEMP_NODE is bound.
**                  add 1 to L_LEVEL.
**                else.
**                  exit.
**                endif.
**              catch CX_SALV_MSG.
**                exit.
**            endtry.
**          enddo.
**
****          " Set Row Outline (Grouping) in Excel
****          if L_LEVEL > 0.
*****    LO_WORKSHEET->SET_ROW_OUTLINE( IV_ROW = LV_ROW IV_LEVEL = L_LEVEL ).
****            LO_WORKSHEET->SET_ROW_OUTLINE( IV_ROW_FROM = LV_ROW IV_ROW_TO = L_LEVEL IV_COLLAPSED = ABAP_FALSE ).
****          endif.
**
**          " --- RANGE-BASED OUTLINING LOGIC ---
**          " If we move to a deeper level, a new group starts
**          if L_LEVEL > LV_PREV_LEVEL.
**            LS_OUTLINE_STACK-LEVEL     = L_LEVEL.
**            LS_OUTLINE_STACK-START_ROW = LV_ROW.
**            append LS_OUTLINE_STACK to LT_OUTLINE_STACK.
**            " If we move to a shallower level, close the groups that ended
**          elseif L_LEVEL < LV_PREV_LEVEL.
**            loop at LT_OUTLINE_STACK into LS_OUTLINE_STACK where LEVEL > L_LEVEL.
**              LO_WORKSHEET->SET_ROW_OUTLINE(
**                IV_ROW_FROM  = LS_OUTLINE_STACK-START_ROW
**                IV_ROW_TO    = LV_ROW - 1
**                IV_COLLAPSED = ABAP_TRUE ).
**              delete LT_OUTLINE_STACK where LEVEL = LS_OUTLINE_STACK-LEVEL.
**            endloop.
**          endif.
**          LV_PREV_LEVEL = L_LEVEL.
**
**
**          " Get the actual data structure
**          LR_DATA = LR_NODE->GET_DATA_ROW( ).
**          assign LR_DATA->* to <DATA>.
**
**          " Determine Row Style based on ABBR_TEXT
***  DATA(LV_ROW_STYLE) = VALUE ZEXCEL_STYLE_GUID( ).
**          data(LV_ROW_STYLE) = value ZEXCEL_CELL_STYLE( ).
**          assign component 'ABBR' of structure <DATA> to field-symbol(<ABBR>).
**
**          if <ABBR> is assigned.
**            read table LT_ABBR_COLOR into data(LS_MATCH) with key ABBR = <ABBR>.
**            if SY-SUBRC = 0.
**              read table LT_STYLE_CACHE into data(LS_CACHE) with key COLOR_NAME = LS_MATCH-COLOR_CODE.
**              if SY-SUBRC = 0.
**                data(LV_CURRENT_STYLE_GUID) = LS_CACHE-GUID.
**              endif.
**            endif.
**
****            if <ABBR_TEXT> = 'Net Revenue' or <ABBR_TEXT> = 'Total Cost of Sales'.
****              LV_ROW_STYLE = LV_STYLE_YELLOW_GUID.
****            elseif <ABBR_TEXT> = 'Gross Revenue' or <ABBR_TEXT> = 'Zakat'.
****              LV_ROW_STYLE = LV_STYLE_RED_GUID.
****            endif.
**          endif.
**
**          " Write visible columns to the Excel row
**          LV_COL = 1.
**          loop at LT_COLUMN_REF into LS_COL_REF.
**            if LS_COL_REF-R_COLUMN->IS_VISIBLE( ) = ABAP_TRUE.
**              assign component LS_COL_REF-COLUMNNAME of structure <DATA> to <FIELD>.
**              if <FIELD> is assigned.
**                data(LV_VALUE) = conv STRING( <FIELD> ).
**
**                " --- IDENTIFY IF NUMERIC (Amount/Quantity) ---
**                data(LO_TYPEDESCR) = CL_ABAP_TYPEDESCR=>DESCRIBE_BY_DATA( <FIELD> ).
**                data(LV_IS_NUMERIC) = ABAP_FALSE.
**                if LO_TYPEDESCR->TYPE_KIND co 'PIF'. " Packed, Integer, or Float
**                  LV_IS_NUMERIC = ABAP_TRUE.
**                endif.
**
**                " --- Fix Minus Sign on the Right ---
**                if LV_VALUE cp '*-'.
**                  shift LV_VALUE by 1 places right circular.
**                  condense LV_VALUE.
**                endif.
**
**                " Apply Indentation to the first column
**                if LV_COL = 1 and L_LEVEL > 0.
**                  do L_LEVEL times.
**                    LV_VALUE = LC_XLSPACE && LV_VALUE.
**                  enddo.
**                endif.
**
**                LO_WORKSHEET->SET_CELL( IP_COLUMN = LV_COL
**                                        IP_ROW    = LV_ROW
**                                        IP_VALUE  = LV_VALUE
***                                        IP_STYLE  = LV_ROW_STYLE
**                                        IP_STYLE  = LV_CURRENT_STYLE_GUID
**                                         ).
**
**                " --- UPDATE MAX WIDTH TRACKER ---
**                read table LT_COL_WIDTHS assigning field-symbol(<LS_W>) with key COL_INDEX = LV_COL.
**                if SY-SUBRC = 0.
**                  data(LV_ACTUAL_LEN) = STRLEN( LV_VALUE ).
**                  " If bold, characters take up ~15% more space
**                  if LV_CURRENT_STYLE_GUID is not initial.
**                    LV_ACTUAL_LEN = LV_ACTUAL_LEN + 2.
**                  endif.
**                  if LV_ACTUAL_LEN > <LS_W>-MAX_LEN.
**                    <LS_W>-MAX_LEN = LV_ACTUAL_LEN.
**                  endif.
**                endif.
**
**              endif.
**              add 1 to LV_COL.
**            endif.
**          endloop.
**
**          clear: LV_CURRENT_STYLE_GUID.
**        endloop.
**
**        " APPLY CALCULATED MAX WIDTHS TO COLUMNS
**        loop at LT_COL_WIDTHS into data(LS_COL_WIDTH).
**          data(LO_COLUMN) = LO_WORKSHEET->GET_COLUMN( IP_COLUMN = LS_COL_WIDTH-COL_INDEX ).
**          " Formula: Max Characters + Padding (5) for safety
**          data(LV_FINAL_WIDTH) = LS_COL_WIDTH-MAX_LEN + 5.
**          LO_COLUMN->SET_WIDTH( IP_WIDTH = LV_FINAL_WIDTH ).
**        endloop.
**
**        " 5. Generate File Stream
**        create object LO_WRITER type ZCL_EXCEL_WRITER_2007.
**        LV_XLSX = LO_WRITER->WRITE_FILE( LO_EXCEL ).
**
**        " 6. Save Dialog [cite: 37]
**        call method CL_GUI_FRONTEND_SERVICES=>FILE_SAVE_DIALOG
**          exporting
**            WINDOW_TITLE      = 'Select File Name/Path'
**            DEFAULT_EXTENSION = 'xlsx'
**          changing
**            FILENAME          = FILENAME
**            PATH              = PATH
**            FULLPATH          = FULLPATH
**          exceptions
**            others            = 5.
**
**        if SY-SUBRC = 0 and FULLPATH is not initial.
**          " Convert XString to Binary Table [cite: 42]
**          call method CL_SWF_UTL_CONVERT_XSTRING=>XSTRING_TO_TABLE
**            exporting
**              I_STREAM = LV_XLSX
**            importing
**              E_TABLE  = LT_XSTRING.
**
**          LV_SIZE = XSTRLEN( LV_XLSX ).
**
**          " Download File [cite: 43]
**          call method CL_GUI_FRONTEND_SERVICES=>GUI_DOWNLOAD
**            exporting
**              BIN_FILESIZE = LV_SIZE
**              FILENAME     = FULLPATH
**              FILETYPE     = 'BIN'
**            changing
**              DATA_TAB     = LT_XSTRING
**            exceptions
**              others       = 24.
**        endif.
**
**      catch CX_SALV_MSG CX_SALV_ERROR ZCX_EXCEL.
**        " Handle SALV errors
**    endtry.
**
**  endmethod.
endmethod.


  method CONVERT_DATE_INTERNAL.

    TRY.
      CONDENSE: i_date_string.
        IF i_date_string CA '-./ '. " Check for common separators
          IF i_date_string CO '0123456789-'. " Check if it might be YYYY-MM-DD
            REPLACE ALL OCCURRENCES OF '-' IN i_date_string WITH ''.
            e_date_internal = i_date_string.
          ELSEIF i_date_string CO '0123456789./'. " Check if it might be DD.MM.YYYY or MM/DD/YYYY
            REPLACE ALL OCCURRENCES OF '.' IN i_date_string WITH '/'.
            SPLIT i_date_string AT '/' INTO DATA(lv_part1) DATA(lv_part2) DATA(lv_part3).
            IF strlen( lv_part1 ) EQ 4. " YYYY/MM/DD format
                CONCATENATE lv_part1 lv_part2 lv_part3 INTO e_date_internal.
            ELSE. " Assume DD/MM/YYYY or MM/DD/YYYY
                CONCATENATE lv_part3 lv_part2 lv_part1 INTO e_date_internal.
            ENDIF.
          ELSE.
            REPLACE ALL OCCURRENCES OF '-' IN i_date_string WITH ''.
            REPLACE ALL OCCURRENCES OF 'JAN' IN i_date_string WITH '01'.
            REPLACE ALL OCCURRENCES OF 'FEB' IN i_date_string WITH '02'.
            REPLACE ALL OCCURRENCES OF 'MAR' IN i_date_string WITH '03'.
            REPLACE ALL OCCURRENCES OF 'APR' IN i_date_string WITH '04'.
            REPLACE ALL OCCURRENCES OF 'MAY' IN i_date_string WITH '05'.
            REPLACE ALL OCCURRENCES OF 'JUN' IN i_date_string WITH '06'.
            REPLACE ALL OCCURRENCES OF 'JUL' IN i_date_string WITH '07'.
            REPLACE ALL OCCURRENCES OF 'AUG' IN i_date_string WITH '08'.
            REPLACE ALL OCCURRENCES OF 'SEP' IN i_date_string WITH '09'.
            REPLACE ALL OCCURRENCES OF 'OCT' IN i_date_string WITH '10'.
            REPLACE ALL OCCURRENCES OF 'NOV' IN i_date_string WITH '11'.
            REPLACE ALL OCCURRENCES OF 'DEC' IN i_date_string WITH '12'.
            e_date_internal = i_date_string.
          ENDIF.

        ELSE. " No separator found, assume it's already YYYYMMDD
          e_date_internal = i_date_string.
        ENDIF.

    CATCH cx_root.

    ENDTRY.

  endmethod.


  METHOD constructor.


    mv_filename = iv_filename.
    mv_last_column_number = iv_last_column_number.
    mv_number_of_rows = iv_number_of_rows.
    mv_first_data_row = iv_first_data_row.
    mv_names_row       = iv_names_row.
    mv_dataelements_row  = iv_dataelements_row.

    me->upload_excel( ).

  ENDMETHOD.


  METHOD change_column_heading.

    TRY.
        DATA(lr_columns) = c_table->get_columns( ).
        DATA(lr_column) = lr_columns->get_column( i_columname ).
        lr_column->set_long_text( i_text_long ).
        lr_column->set_visible( i_visible ).

        IF i_text_short NE space.
          lr_column->set_short_text( i_text_short ).
        ENDIF.

        IF i_text_medium NE space.
          lr_column->set_medium_text( i_text_medium ).
        ENDIF.

      CATCH cx_salv_not_found.

    ENDTRY.

  ENDMETHOD.


  method CALC_30_DAYS_DIFF.

    DATA(year_from) = i_date_from+0(4).
    DATA(month_from) = i_date_from+4(2).
    DATA(day_from) = i_date_from+6(2).

    DATA(year_to) = i_date_to+0(4).
    DATA(month_to) = i_date_to+4(2).
    DATA(day_to) = i_date_to+6(2).

    re_days = ( ( year_to - year_from ) * 360 ) +
              ( ( month_to - month_from ) * 30 ) +
              ( day_to - day_from ).


  endmethod.


  METHOD build_table_from_excel.



    TRY.
        DATA(lr_structure) = cl_abap_structdescr=>create( me->build_components_table( ) ).
        DATA(lr_table) = cl_abap_tabledescr=>create( p_line_type = CAST #( lr_structure ) ).
      CATCH cx_sy_struct_creation.

      CATCH cx_sy_table_creation.

    ENDTRY.

    CREATE DATA ms_data TYPE HANDLE lr_structure.

    CREATE DATA mt_data TYPE HANDLE lr_table.

  ENDMETHOD.


  METHOD build_components_table.



    DATA: lr_description TYPE REF TO cl_abap_typedescr.

    mt_name_dataelement = VALUE #( FOR i IN mt_excel_data
                                   WHERE ( row = mv_dataelements_row )
                                    (
                                      name    = mt_excel_data[ col = i-col row = mv_names_row ]-value
                                      dt_name = i-value
                                     )
                                  ).

    LOOP AT mt_name_dataelement ASSIGNING FIELD-SYMBOL(<ls_name_dataelement>).
      cl_abap_typedescr=>describe_by_name(
        EXPORTING
            p_name = CONV #( <ls_name_dataelement>-dt_name )
*            p_name = <ls_name_dataelement>-dt_name
        RECEIVING
            p_descr_ref = lr_description
        EXCEPTIONS
            type_not_found = 1
            OTHERS         = 2 ).
      IF sy-subrc <> 0.

      ELSE.
        APPEND VALUE #( name = <ls_name_dataelement>-name
                        type = cl_abap_elemdescr=>get_by_kind( p_type_kind = lr_description->type_kind
                                                               p_length    = lr_description->length
                                                               p_decimals  = lr_description->decimals ) ) TO rt_components.
      ENDIF.
    ENDLOOP.

    CHECK mt_components IS INITIAL.
    mt_components = rt_components.

  ENDMETHOD.


  method BP_EXTEND_ROLE.

    DATA: lt_Ret TYPE bapiret2_t.
        LOOP AT t_role INTO DATA(ls_role).
          CLEAR: lt_ret[].
          CALL FUNCTION 'BAPI_BUPA_ROLE_ADD_2'
            EXPORTING
              businesspartner     = bp
*             BUSINESSPARTNERROLECATEGORY       =
*             ALL_BUSINESSPARTNERROLES          = ' '
              businesspartnerrole = ls_role-role
*             DIFFERENTIATIONTYPEVALUE          =
              validfromdate       = ls_role-valid_from
*             VALIDUNTILDATE      = '99991231'
            TABLES
              return              = lt_ret.

          IF line_exists( lt_ret[ type = 'E' ] ).
            APPEND LINES OF lt_ret TO t_ret.
          ELSE.
            CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
              EXPORTING
                wait = 'X'.

          ENDIF.

        ENDLOOP.

  endmethod.


  METHOD BAL_COLUMN_SETTING.
    DATA(colname) = VALUE lvc_fname( ).
    DATA(colname2) = VALUE lvc_fname( ).

    DO 13 TIMES .

      CASE sy-index.
        WHEN '1'.
          colname = 'JAN'.
          colname2 = 'JANC'.
        WHEN '2'.
          colname = 'FEB'.
          colname2 = 'FEBC'.
        WHEN '3'.
          colname = 'MAR'.
          colname2 = 'MARC'.
        WHEN '4'.
          colname = 'APR'.
          colname2 = 'APRC'.
        WHEN '5'.
          colname = 'MAY'.
          colname2 = 'MAYC'.
        WHEN '6'.
          colname = 'JUN'.
          colname2 = 'JUNC'.
        WHEN '7'.
          colname = 'JUL'.
          colname2 = 'JULC'.
        WHEN '8'.
          colname = 'AUG'.
          colname2 = 'AUGC'.
        WHEN '9'.
          colname = 'SEP'.
          colname2 = 'SEPC'.
        WHEN '10'.
          colname = 'OCT'.
          colname2 = 'OCTC'.
        WHEN '11'.
          colname = 'NOV'.
          colname2 = 'NOVC'.
        WHEN '12'.
          colname = 'DEC'.
          colname2 = 'DECC'.
      ENDCASE.

      DATA(ls_period) = itr_period[ 1 ].
        IF sy-index >= ls_period-low AND sy-index <= ls_period-high.
          DATA(lv_visible) = abap_true. " Within range: Visible
        ELSE.
          lv_visible = abap_false. " Outside range: Hidden
        ENDIF.

      DATA(colhead) = colname && i_month_head_sub_string.
      DATA(colhead2) = colname && i_month_head_comp_sub_string.
      CALL METHOD zcl_functions_global=>change_column_heading
        EXPORTING
          i_columname   = colname
          i_text_short  = CONV scrtext_s( colhead )
          i_text_medium = CONV scrtext_m( colhead )
          i_text_long   = CONV scrtext_l( colhead )
          i_visible     = lv_visible
        CHANGING
          c_table       = c_table.

      ls_period = itr_period_comparison[ 1 ].
      IF sy-index >= ls_period-low AND sy-index <= ls_period-high.
        lv_visible = abap_true. " Within range: Visible
      ELSE.
        lv_visible = abap_false. " Outside range: Hidden
      ENDIF.

      CALL METHOD zcl_functions_global=>change_column_heading
        EXPORTING
          i_columname   = colname2
          i_text_short  = CONV scrtext_s( colhead2 )
          i_text_medium = CONV scrtext_m( colhead2 )
          i_text_long   = CONV scrtext_l( colhead2 )
          i_visible     = abap_false
        CHANGING
          c_table       = c_table.

    ENDDO.

    CALL METHOD zcl_functions_global=>change_column_heading
      EXPORTING
        i_columname   = 'FKBER'
*        i_text_short  =
*        i_text_medium =
        i_text_long   = ''
        i_visible     = abap_false
      CHANGING
        c_table       = c_table
        .

    CALL METHOD zcl_functions_global=>change_column_heading
      EXPORTING
        i_columname   = 'KOSTL'
*        i_text_short  =
*        i_text_medium =
        i_text_long   = ''
        i_visible     = abap_false
      CHANGING
        c_table       = c_table
        .

    CALL METHOD zcl_functions_global=>change_column_heading
      EXPORTING
        i_columname   = 'KTEXT'
*        i_text_short  =
*        i_text_medium =
        i_text_long   = ''
        i_visible     = abap_false
      CHANGING
        c_table       = c_table
        .

    colname = 'ACTUALS_YTD'.
    colhead = 'YTD' && i_month_head_sub_string..
    CALL METHOD zcl_functions_global=>change_column_heading
      EXPORTING
        i_columname   = colname
        i_text_short  = CONV scrtext_s( colhead )
        i_text_medium = CONV scrtext_m( colhead )
        i_text_long   = CONV scrtext_l( colhead )
      CHANGING
        c_table       = c_table.

    colname = 'ACTUALS_YTDC'.
    colhead = 'YTD' && i_month_head_comp_sub_string.
    CALL METHOD zcl_functions_global=>change_column_heading
      EXPORTING
        i_columname   = colname
        i_text_short  = CONV scrtext_s( colhead )
        i_text_medium = CONV scrtext_m( colhead )
        i_text_long   = CONV scrtext_l( colhead )
        i_visible     = abap_false
      CHANGING
        c_table       = c_table.


  ENDMETHOD.
ENDCLASS.
