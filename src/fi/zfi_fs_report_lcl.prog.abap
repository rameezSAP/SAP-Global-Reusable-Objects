*&---------------------------------------------------------------------*
*& Include          ZFI_FS_REPORT_LCL
*&---------------------------------------------------------------------*
CLASS: lcl_handle_events DEFINITION DEFERRED.

*---------------------------------------------------------------------*
*       CLASS lcl_handle_events DEFINITION
*---------------------------------------------------------------------*
* §4.1 define a local class for handling events of cl_salv_table
*---------------------------------------------------------------------*
CLASS lcl_handle_events DEFINITION.
  PUBLIC SECTION.
    METHODS:
      on_user_command FOR EVENT added_function OF cl_salv_events
        IMPORTING e_salv_function.
ENDCLASS.                    "lcl_handle_events DEFINITION
*---------------------------------------------------------------------*
*       CLASS lcl_handle_events IMPLEMENTATION
*---------------------------------------------------------------------*
* §4.2 implement the events for handling the events of cl_salv_table
*---------------------------------------------------------------------*
CLASS lcl_handle_events IMPLEMENTATION.
  METHOD on_user_command.
    BREAK hnaeem_ext.
    TRY.
        DATA(lt_selected_nodes) = gr_tree->get_selections( )->get_selected_nodes( ).
        CASE e_salv_function.
          WHEN 'DEL'.
            IF lines( lt_selected_nodes ) EQ 0.
              gr_tree->get_nodes( )->delete_all( ).
            ELSE.
              LOOP AT lt_selected_nodes INTO DATA(ls_node).
                DATA(lo_node) = gr_tree->get_nodes( )->get_node( ls_node-key ).
                lo_node->delete( ).
              ENDLOOP.
            ENDIF.
          WHEN 'EXPA'.
            IF lines( lt_selected_nodes ) EQ 0.
              gr_tree->get_nodes( )->expand_all( ).
            ELSE.
              LOOP AT lt_selected_nodes INTO ls_node.
                lo_node = gr_tree->get_nodes( )->get_node( ls_node-key ).
                lo_node->expand( ).
              ENDLOOP.
            ENDIF.

          WHEN '&EXPE'.
            BREAK hnaeem_ext.
*            IF sy-repid ne 'ZFI_CUSTOMER_AGING_RPT'.
            DATA(lr_period) = VALUE PIQ_SELOPT_T( ( sign = 'I' option = 'BT' low = s_period-low high = s_period-high ) ).
            DATA(lr_period_c) = VALUE PIQ_SELOPT_T( ( sign = 'I' option = 'BT' low = s_cper-low high = s_cper-high ) ).
            CASE 'X'.
              WHEN r_pnl.
                DATA(rpt_type) = CONV zde_rpt_type( 'PNL' ).
              WHEN r_bal.
                rpt_type = 'BAL'.
              WHEN r_cfl.
                rpt_type = 'CFL'.
            ENDCASE.

            IF r_sta EQ 'X'.
              rpt_Type = rpt_Type && 'ST'.
            ENDIF.

*            CALL METHOD zcl_functions_global=>CONVERT_TREE_TO_XLSX_SAVE
*              EXPORTING
*                ir_tree  = gr_tree
**                ir_table =
*                i_colheading = ' - ' && p_gjahr
*                i_colheading_comparison = ' - ' && p_cgjahr
*                itr_period = lr_period
*                itr_period_comparison = lr_period_c
*                i_rpt_type = CONV ZDE_RPT_TYPE( rpt_type )
*                i_cprog = sy-repid
*                .

            call method ZCL_FUNCTIONS_GLOBAL=>CONVERT_TREE2XLSX_ABAP2XLSX
              exporting
                IR_TREE  = gr_tree
*                IR_TABLE =
                I_CPROG  = sy-repid
                I_RPT_TYPE = rpt_type
                .

*            ENDIF.


        ENDCASE.
      CATCH cx_salv_msg cx_salv_error.
    ENDTRY.
  ENDMETHOD.                    "on_user_command

ENDCLASS.
