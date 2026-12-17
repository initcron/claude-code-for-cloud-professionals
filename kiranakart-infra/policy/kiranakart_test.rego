package main

import rego.v1

test_raw_bucket_denied if {
	deny["aws_s3_bucket.reports: use the module in modules/, not a raw aws_s3_bucket"] with input as {"resource": {"aws_s3_bucket": {"reports": [{"bucket": "x"}]}}}
}

test_missing_tag_denied if {
	deny["module.b: tag CostCentre is missing"] with input as {"module": {"b": [{"source": "./modules/s3_bucket", "name": "kk-${var.env}-aps1-b", "tags": {"Owner": "o", "DataClass": "public"}}]}}
}

test_bad_dataclass_denied if {
	count(deny) == 1 with input as {"module": {"b": [{"source": "./modules/s3_bucket", "name": "kk-${var.env}-aps1-b", "tags": {"Owner": "o", "CostCentre": "C", "DataClass": "secret"}}]}}
}

test_confidential_bucket_needs_kms if {
	deny["module.b: confidential data must use kms_key_alias alias/kk-data"] with input as {"module": {"b": [{"source": "./modules/s3_bucket", "name": "kk-${var.env}-aps1-b", "tags": {"Owner": "o", "CostCentre": "C", "DataClass": "confidential"}}]}}
}

test_wrong_kms_denied if {
	deny["module.q: restricted data must use kms_key_alias alias/kk-data"] with input as {"module": {"q": [{"source": "./modules/sqs", "name": "kk-${var.env}-aps1-q", "kms_key_alias": "alias/other", "tags": {"Owner": "o", "CostCentre": "C", "DataClass": "restricted"}}]}}
}

test_bad_name_denied if {
	deny["module.b: name \"finance-reports\" does not follow kk-<env>-aps1-<purpose>"] with input as {"module": {"b": [{"source": "./modules/s3_bucket", "name": "finance-reports", "tags": {"Owner": "o", "CostCentre": "C", "DataClass": "public"}}]}}
}

test_good_module_passes if {
	count(deny) == 0 with input as {"module": {"b": [{"source": "./modules/s3_bucket", "name": "kk-${var.env}-aps1-b", "kms_key_alias": "alias/kk-data", "tags": {"Owner": "o", "CostCentre": "C", "DataClass": "confidential"}}]}}
}
