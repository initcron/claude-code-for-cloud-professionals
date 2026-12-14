# Chapter 3 prompts and commands

Files here: `aws-config-agent-profile.ini` (R3.3, placeholders: account 111122223333,
start URL kiranakart.awsapps.com), `scp-agent-path-readonly.json` (V3.5; NotAction now
includes cloudtrail:LookupEvents), `sandbox-settings.json` (R3.6; the masking keys are
not in the chapter yet, so this is only the sandbox and network part as printed),
`sandbox-test-bucket.tf` (R3.7, applied by Gourav's own profile, never by Claude).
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
  --lookup-attributes AttributeKey=Username,AttributeValue=<your-session-name> \
  --max-results 20 --profile kk-admin
```

Try it in ten minutes (R3.14), no cloud calls:

```bash
env | grep -i -E 'aws|azure|google|token|secret|key' | wc -l   # count only; the chapter prints the list
ls ~/.aws ~/.kube ~/.config/gcloud 2>/dev/null
claude mcp list
```
