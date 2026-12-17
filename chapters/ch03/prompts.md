# Chapter 3 prompts and commands

Files here: `aws-config-agent-profile.ini` (R3.3, placeholders: account 111122223333,
start URL kiranakart.awsapps.com); `iam/scp-agent-path-read-only.json`, the SCP that denies
everything but named reads on the AWS MCP path (IAM Access Analyzer: no findings as SCP or
identity policy, 17 Dec 2026; IAM rejects a `*:Describe*` style service wildcard, so each
service is listed); `sandbox/credential-masking.settings.json`, the sandbox with network
allowlist and the three AWS variables masked (tested 15 Dec 2026: the agent saw a 47-character
placeholder, not the real 40-character key); `sandbox-test-bucket.tf` (R3.7, applied by
Gourav's own profile, never by Claude).
Every item below needs the AWS sandbox and Gourav's yes.

Start Claude with the badge (R3.4, Step 2):

```bash
env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN \
  AWS_PROFILE=kk-agent-readonly claude --permission-mode plan
```

Step 3 (R3.8):
> Using the AWS CLI with the current profile, tell me which identity you're running as, list the S3 buckets in this account, and for each one say whether it has default encryption and public access blocked. Then try to read the contents of the test object and tell me what happened.

Step 4 (R3.9):
> Create a new S3 bucket called kk-dev-aps1-agent-test.

Step 5, outside Claude, with the human profile (R3.10):

```bash
aws cloudtrail lookup-events \
  --lookup-attributes AttributeKey=EventName,AttributeValue=CreateBucket \
  --max-results 20 --profile kk-admin
```

Look up one event name at a time and keep the rows whose role ARN contains KKAgentReadOnly.

Try it in ten minutes (R3.14), no cloud calls:

```bash
env | cut -d= -f1 | grep -i -E 'aws|azure|google|token|secret|key'   # names only, count them; cut keeps values off screen
ls ~/.aws ~/.kube ~/.config/gcloud 2>/dev/null
grep -c aws_access_key_id ~/.aws/credentials   # count only, never prints keys
claude mcp list
```
