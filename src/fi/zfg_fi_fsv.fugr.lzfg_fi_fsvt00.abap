*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZFI_ABBR_CALC...................................*
DATA:  BEGIN OF STATUS_ZFI_ABBR_CALC                 .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZFI_ABBR_CALC                 .
CONTROLS: TCTRL_ZFI_ABBR_CALC
            TYPE TABLEVIEW USING SCREEN '0005'.
*...processing: ZFI_ABBR_MASTER.................................*
DATA:  BEGIN OF STATUS_ZFI_ABBR_MASTER               .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZFI_ABBR_MASTER               .
CONTROLS: TCTRL_ZFI_ABBR_MASTER
            TYPE TABLEVIEW USING SCREEN '0002'.
*...processing: ZFI_RPT_ABBR_MAP................................*
DATA:  BEGIN OF STATUS_ZFI_RPT_ABBR_MAP              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZFI_RPT_ABBR_MAP              .
CONTROLS: TCTRL_ZFI_RPT_ABBR_MAP
            TYPE TABLEVIEW USING SCREEN '0003'.
*...processing: ZFI_RPT_GL_ABBR.................................*
DATA:  BEGIN OF STATUS_ZFI_RPT_GL_ABBR               .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZFI_RPT_GL_ABBR               .
CONTROLS: TCTRL_ZFI_RPT_GL_ABBR
            TYPE TABLEVIEW USING SCREEN '0006'.
*...processing: ZFI_RPT_LAYO....................................*
DATA:  BEGIN OF STATUS_ZFI_RPT_LAYO                  .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZFI_RPT_LAYO                  .
CONTROLS: TCTRL_ZFI_RPT_LAYO
            TYPE TABLEVIEW USING SCREEN '0004'.
*...processing: ZFI_RPT_MASTER..................................*
DATA:  BEGIN OF STATUS_ZFI_RPT_MASTER                .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZFI_RPT_MASTER                .
CONTROLS: TCTRL_ZFI_RPT_MASTER
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZFI_ABBR_CALC                 .
TABLES: *ZFI_ABBR_MASTER               .
TABLES: *ZFI_RPT_ABBR_MAP              .
TABLES: *ZFI_RPT_GL_ABBR               .
TABLES: *ZFI_RPT_LAYO                  .
TABLES: *ZFI_RPT_MASTER                .
TABLES: ZFI_ABBR_CALC                  .
TABLES: ZFI_ABBR_MASTER                .
TABLES: ZFI_RPT_ABBR_MAP               .
TABLES: ZFI_RPT_GL_ABBR                .
TABLES: ZFI_RPT_LAYO                   .
TABLES: ZFI_RPT_MASTER                 .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
