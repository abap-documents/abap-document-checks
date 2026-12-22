CLASS ltcl_test DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS scenario FOR TESTING.
ENDCLASS.
CLASS ltcl_test IMPLEMENTATION.
  METHOD scenario.
    DATA ref TYPE zabapdoc_cl_adoc_checks=>ty_record.
    CLEAR ref.
    ref-format = `XML`.
    ref-number = `42`.
    ref-net = 100.
    ref-tax = 19.
    ref-gross = 119.
    ref-currency = `EUR`.
    ref-positions = 1.
    ref-bytes = 400.
    DATA temp1 TYPE zabapdoc_cl_adoc_checks=>ty_records.
    CLEAR temp1.
    INSERT ref INTO TABLE temp1.
    DATA found TYPE zabapdoc_cl_adoc_checks=>ty_issues.
    found = zabapdoc_cl_adoc_checks=>compare( reference = ref documents = temp1 ).
    cl_abap_unit_assert=>assert_initial( found ).
    DATA other LIKE ref.
    other = ref.
    other-format = 'PDF'. other-tax = 7. other-bytes = 999. other-currency = 'USD'.
    DATA temp3 TYPE zabapdoc_cl_adoc_checks=>ty_records.
    CLEAR temp3.
    INSERT other INTO TABLE temp3.
    found = zabapdoc_cl_adoc_checks=>compare( reference = ref documents = temp3 max_bytes = 500 ).
    cl_abap_unit_assert=>assert_equals( act = lines( found ) exp = 3 ).
  ENDMETHOD.
ENDCLASS.
