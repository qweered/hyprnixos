{ den, ... }:
{
  den.aspects.ai-tools.includes = [
    den.aspects.claude-code
    den.aspects.codex
    den.aspects.opencode
    den.aspects.t3code
  ];
}
