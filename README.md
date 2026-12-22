# abap-document-checks

Cross-format document validation, business rules and consistency checks for ABAP.

Compare normalized business values extracted independently from each priced document with `zabapdoc_cl_adoc_checks=>compare`.
Supply two-decimal net, tax and gross amounts before settlements. Use separate checks for price-free packing slips and labels. E identifies a blocking mismatch and W an unknown byte count. This API consumes extracted records. Use the individual format libraries for parsing and independent validators for conformance.

Install the tagged source with abapGit in its own package. Use the paired -702 tag on older systems. Run `npm ci` and `npm test` on Node 22. Checks use synthetic data and transpiled ABAP. Target system activation remains unverified.
