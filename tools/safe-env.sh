# tools/safe-env.sh: source this before any verification run.
# Hides every AWS credential source from the shell and from Claude Code,
# turns off auto memory, and points kubectl at a fake cluster if one is given.
unset AWS_PROFILE AWS_DEFAULT_PROFILE AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN AWS_SECURITY_TOKEN
unset AWS_ROLE_ARN AWS_WEB_IDENTITY_TOKEN_FILE AWS_CONTAINER_CREDENTIALS_FULL_URI AWS_CONTAINER_CREDENTIALS_RELATIVE_URI
unset GOOGLE_APPLICATION_CREDENTIALS CLOUDSDK_CONFIG ARM_CLIENT_SECRET ARM_CLIENT_ID
export AWS_CONFIG_FILE=/dev/null AWS_SHARED_CREDENTIALS_FILE=/dev/null
export AWS_EC2_METADATA_DISABLED=true
export CLAUDE_CODE_DISABLE_AUTO_MEMORY=1
export CHECKPOINT_DISABLE=1
# A chapter that needs kubectl (ch04, ch09) ships a fake kubeconfig that points at 127.0.0.1:9.
if [ -n "${CCBOOK_FAKE_KUBECONFIG:-}" ] && [ -f "$CCBOOK_FAKE_KUBECONFIG" ]; then
  export KUBECONFIG="$CCBOOK_FAKE_KUBECONFIG"
else
  export KUBECONFIG=/dev/null
fi
