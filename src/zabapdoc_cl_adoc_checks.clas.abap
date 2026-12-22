CLASS zabapdoc_cl_adoc_checks DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_record,
             format TYPE string, number TYPE string, currency TYPE string,
             net TYPE p LENGTH 16 DECIMALS 2, tax TYPE p LENGTH 16 DECIMALS 2,
             gross TYPE p LENGTH 16 DECIMALS 2, positions TYPE i, bytes TYPE i,
           END OF ty_record,
           ty_records TYPE STANDARD TABLE OF ty_record WITH DEFAULT KEY,
           BEGIN OF ty_issue, format TYPE string, severity TYPE string, code TYPE string, END OF ty_issue,
           ty_issues TYPE STANDARD TABLE OF ty_issue WITH DEFAULT KEY.
    CLASS-METHODS compare IMPORTING reference TYPE ty_record documents TYPE ty_records
      max_bytes TYPE i DEFAULT 10485760 RETURNING VALUE(issues) TYPE ty_issues.
ENDCLASS.

CLASS zabapdoc_cl_adoc_checks IMPLEMENTATION.
  METHOD compare.
    IF documents IS INITIAL. DATA temp5 TYPE zabapdoc_cl_adoc_checks=>ty_issue.
                             CLEAR temp5.
                             temp5-severity = `E`.
                             temp5-code = `NO_DOCUMENTS`.
                             INSERT temp5 INTO TABLE issues. ENDIF.
    IF reference-number IS INITIAL OR reference-currency IS INITIAL OR reference-positions <= 0
       OR reference-net + reference-tax <> reference-gross.
      DATA temp6 TYPE zabapdoc_cl_adoc_checks=>ty_issue.
      CLEAR temp6.
      temp6-severity = `E`.
      temp6-code = `REFERENCE`.
      INSERT temp6 INTO TABLE issues.
    ENDIF.
    DATA item LIKE LINE OF documents.
    LOOP AT documents INTO item.
      IF item-format IS INITIAL OR item-number IS INITIAL OR item-number <> reference-number.
        DATA temp7 TYPE zabapdoc_cl_adoc_checks=>ty_issue.
        CLEAR temp7.
        temp7-format = item-format.
        temp7-severity = `E`.
        temp7-code = `IDENTITY`.
        INSERT temp7 INTO TABLE issues.
      ENDIF.
      IF item-currency <> reference-currency.
        DATA temp8 TYPE zabapdoc_cl_adoc_checks=>ty_issue.
        CLEAR temp8.
        temp8-format = item-format.
        temp8-severity = `E`.
        temp8-code = `CURRENCY`.
        INSERT temp8 INTO TABLE issues.
      ENDIF.
      IF item-net + item-tax <> item-gross OR item-gross <> reference-gross
          OR item-net <> reference-net OR item-tax <> reference-tax.
        DATA temp9 TYPE zabapdoc_cl_adoc_checks=>ty_issue.
        CLEAR temp9.
        temp9-format = item-format.
        temp9-severity = `E`.
        temp9-code = `TOTALS`.
        INSERT temp9 INTO TABLE issues.
      ENDIF.
      IF item-positions <> reference-positions.
        DATA temp10 TYPE zabapdoc_cl_adoc_checks=>ty_issue.
        CLEAR temp10.
        temp10-format = item-format.
        temp10-severity = `E`.
        temp10-code = `POSITIONS`.
        INSERT temp10 INTO TABLE issues.
      ENDIF.
      IF item-bytes > max_bytes OR item-bytes < 0.
        DATA temp11 TYPE zabapdoc_cl_adoc_checks=>ty_issue.
        CLEAR temp11.
        temp11-format = item-format.
        temp11-severity = `E`.
        temp11-code = `SIZE`.
        INSERT temp11 INTO TABLE issues.
      ELSEIF item-bytes = 0.
        DATA temp12 TYPE zabapdoc_cl_adoc_checks=>ty_issue.
        CLEAR temp12.
        temp12-format = item-format.
        temp12-severity = `W`.
        temp12-code = `UNKNOWN_SIZE`.
        INSERT temp12 INTO TABLE issues.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
