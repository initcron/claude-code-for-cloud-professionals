# agent/minimal.py: the chapter 12 "smallest useful program", as printed.
# Illustrative until run (marker R12.1). Change cwd to your checkout.
import asyncio
from claude_agent_sdk import query, ClaudeAgentOptions

async def main():
    options = ClaudeAgentOptions(
        allowed_tools=["Read", "Grep", "Glob"],
        permission_mode="dontAsk",
        model="sonnet",
        cwd="/work/kk-infra",
    )
    async for message in query(
        prompt="List every Terraform module and what it creates.",
        options=options,
    ):
        print(message)

asyncio.run(main())
