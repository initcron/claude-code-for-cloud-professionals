# policy/kiranakart.rego: KiranaKart's house rules from CLAUDE.md, as code.
# Run from the repo root on the root .tf files (modules may hold raw resources):
#   conftest test --parser hcl2 -p policy *.tf
package main

import rego.v1

raw_types := {"aws_s3_bucket", "aws_instance", "aws_db_instance"}

required_tags := {"Owner", "CostCentre", "DataClass"}

data_classes := {"public", "internal", "confidential", "restricted"}

# Raw buckets, instances and databases belong inside modules/.
deny contains msg if {
	some rtype, _ in input.resource
	raw_types[rtype]
	some name, _ in input.resource[rtype]
	msg := sprintf("%s.%s: use the module in modules/, not a raw %s", [rtype, name, rtype])
}

# Every module call that takes tags carries Owner, CostCentre and DataClass.
deny contains msg if {
	some mname, calls in input.module
	some call in calls
	call.tags
	some tag in required_tags
	not call.tags[tag]
	msg := sprintf("module.%s: tag %s is missing", [mname, tag])
}

deny contains msg if {
	some mname, calls in input.module
	some call in calls
	dc := call.tags.DataClass
	not data_classes[dc]
	msg := sprintf("module.%s: DataClass %q is not one of public, internal, confidential, restricted", [mname, dc])
}

# Confidential and restricted data use the kk-data KMS key.
deny contains msg if {
	some mname, calls in input.module
	some call in calls
	call.tags.DataClass in {"confidential", "restricted"}
	call.kms_key_alias != "alias/kk-data"
	msg := sprintf("module.%s: %s data must use kms_key_alias alias/kk-data", [mname, call.tags.DataClass])
}

# The bucket and queue modules default to AWS-managed keys, so the alias must be set.
kms_required_sources := {"./modules/s3_bucket", "./modules/sqs"}

deny contains msg if {
	some mname, calls in input.module
	some call in calls
	call.tags.DataClass in {"confidential", "restricted"}
	kms_required_sources[call.source]
	not call.kms_key_alias
	msg := sprintf("module.%s: %s data must use kms_key_alias alias/kk-data", [mname, call.tags.DataClass])
}

# Names follow kk-<env>-aps1-<purpose> (a bare kk-<env>-aps1 prefix is fine for modules that add their own suffixes).
deny contains msg if {
	some mname, calls in input.module
	some call in calls
	is_string(call.name)
	not regex.match(`^kk-\$\{var\.env\}-aps1(-[a-z0-9-]+)?$`, call.name)
	msg := sprintf("module.%s: name %q does not follow kk-<env>-aps1-<purpose>", [mname, call.name])
}
