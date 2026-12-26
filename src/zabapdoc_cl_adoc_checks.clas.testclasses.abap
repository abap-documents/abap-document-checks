CLASS ltcl_test DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA ref TYPE zabapdoc_cl_adoc_checks=>ty_record.
    METHODS setup.
    METHODS scenario FOR TESTING.
    METHODS no_documents FOR TESTING.
    METHODS invalid_reference FOR TESTING.
    METHODS each_mismatch FOR TESTING.
    METHODS size_limits FOR TESTING.
    "! severity and code of every issue of one document against the reference
    METHODS codes
      IMPORTING document      TYPE zabapdoc_cl_adoc_checks=>ty_record
      RETURNING VALUE(result) TYPE string.
ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.
  METHOD setup.
    CLEAR ref.
    ref-format = `XML`.
    ref-number = `42`.
    ref-currency = `EUR`.
    ref-net = 100.
    ref-tax = 19.
    ref-gross = 119.
    ref-positions = 1.
    ref-bytes = 400.
  ENDMETHOD.

  METHOD codes.
    DATA temp1 TYPE zabapdoc_cl_adoc_checks=>ty_records.
    CLEAR temp1.
    INSERT document INTO TABLE temp1.
    DATA issues TYPE zabapdoc_cl_adoc_checks=>ty_issues.
    issues = zabapdoc_cl_adoc_checks=>compare( reference = ref
                                                     documents = temp1
                                                     max_bytes = 500 ).
    DATA issue LIKE LINE OF issues.
    LOOP AT issues INTO issue.
      result = |{ result }{ issue-severity } { issue-code };|.
    ENDLOOP.
  ENDMETHOD.

  METHOD scenario.
    DATA temp3 TYPE zabapdoc_cl_adoc_checks=>ty_records.
    CLEAR temp3.
    INSERT ref INTO TABLE temp3.
    DATA found TYPE zabapdoc_cl_adoc_checks=>ty_issues.
    found = zabapdoc_cl_adoc_checks=>compare( reference = ref
                                                    documents = temp3 ).
    cl_abap_unit_assert=>assert_initial( found ).
    DATA other LIKE ref.
    other = ref.
    other-format = 'PDF'.
    other-tax = 7.
    other-bytes = 999.
    other-currency = 'USD'.
    DATA temp5 TYPE zabapdoc_cl_adoc_checks=>ty_records.
    CLEAR temp5.
    INSERT other INTO TABLE temp5.
    found = zabapdoc_cl_adoc_checks=>compare( reference = ref
                                              documents = temp5
                                              max_bytes = 500 ).
    cl_abap_unit_assert=>assert_equals( act = lines( found )
                                        exp = 3 ).
  ENDMETHOD.

  METHOD no_documents.
    DATA temp7 TYPE zabapdoc_cl_adoc_checks=>ty_records.
    CLEAR temp7.
    DATA temp1 TYPE zabapdoc_cl_adoc_checks=>ty_issues.
    CLEAR temp1.
    DATA temp2 LIKE LINE OF temp1.
    temp2-severity = `E`.
    temp2-code = `NO_DOCUMENTS`.
    INSERT temp2 INTO TABLE temp1.
    cl_abap_unit_assert=>assert_equals( act = zabapdoc_cl_adoc_checks=>compare( reference = ref
                                                                                documents = temp7 )
                                        exp = temp1 ).
  ENDMETHOD.

  METHOD invalid_reference.
    ref-positions = 0.
    cl_abap_unit_assert=>assert_equals( act = codes( ref )
                                        exp = `E REFERENCE;` ).
    ref-positions = 1.
    ref-gross = 120.
    cl_abap_unit_assert=>assert_equals( act = codes( ref )
                                        exp = `E REFERENCE;E TOTALS;` ).
    ref-gross = 119.
    CLEAR ref-number.
    cl_abap_unit_assert=>assert_equals( act = codes( ref )
                                        exp = `E REFERENCE;E IDENTITY;` ).
  ENDMETHOD.

  METHOD each_mismatch.
    DATA other LIKE ref.
    other = ref.
    CLEAR other-format.
    cl_abap_unit_assert=>assert_equals( act = codes( other )
                                        exp = `E IDENTITY;` ).
    other = ref.
    other-number = `43`.
    cl_abap_unit_assert=>assert_equals( act = codes( other )
                                        exp = `E IDENTITY;` ).
    other = ref.
    other-currency = `USD`.
    cl_abap_unit_assert=>assert_equals( act = codes( other )
                                        exp = `E CURRENCY;` ).
    " consistent in itself with the same gross amount, but another split
    other = ref.
    other-net = 101.
    other-tax = 18.
    cl_abap_unit_assert=>assert_equals( act = codes( other )
                                        exp = `E TOTALS;` ).
    other = ref.
    other-positions = 2.
    cl_abap_unit_assert=>assert_equals( act = codes( other )
                                        exp = `E POSITIONS;` ).
  ENDMETHOD.

  METHOD size_limits.
    DATA other LIKE ref.
    other = ref.
    other-bytes = 500.
    cl_abap_unit_assert=>assert_initial( codes( other ) ).
    other-bytes = 501.
    cl_abap_unit_assert=>assert_equals( act = codes( other )
                                        exp = `E SIZE;` ).
    other-bytes = -1.
    cl_abap_unit_assert=>assert_equals( act = codes( other )
                                        exp = `E SIZE;` ).
    other-bytes = 0.
    cl_abap_unit_assert=>assert_equals( act = codes( other )
                                        exp = `W UNKNOWN_SIZE;` ).
  ENDMETHOD.
ENDCLASS.
