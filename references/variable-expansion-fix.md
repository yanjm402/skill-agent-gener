# Variable Expansion Fix - Technical Details

## Problem

During agent creation, Bash heredoc (`<< EOF`) was not properly expanding variables when followed by underscores or other characters.

### Examples of Failed Expansion

**Before Fix:**
```bash
cat > IDENTITY.md << EOF
_Role: $ROLE_
_Created: $CREATION_DATE_
EOF

# Result (WRONG):
_Role: $ROLE_
_Created: $CREATION_DATE_
```

**Root Cause:**
- Bash interpreted `${ROLE}_` as variable name `ROLE_` (which doesn't exist)
- Similarly, `$CREATION_DATE_` was interpreted as variable `CREATION_DATE_`
- Heredoc with `EOF` (unquoted) does expand variables, but variable name boundaries were ambiguous

## Solution

### Method 1: Use `printf` Instead of Heredoc ✅ (Recommended)

```bash
# Using printf - guarantees proper variable expansion
printf '%s\n' \
  "_Role: ${ROLE}_" \
  "_Created: ${CREATION_DATE}_" \
  "_Feishu App: ${FEISHU_APP_ID}_" \
  "_Feishu Account: ${FEISHU_ACCOUNT_ID}_" \
  > "$WORKSPACE_DIR/IDENTITY.md"
```

**Advantages:**
- Each argument is separately expanded before printf receives it
- No ambiguity about variable name boundaries
- Consistent behavior across different Bash versions
- Easier to debug (each line is explicit)

### Method 2: Use Heredoc with Proper Delimiters

```bash
# If heredoc is needed, use explicit braces and no trailing chars
cat > IDENTITY.md << EOF
_Role: \${ROLE}_
_Created: \${CREATION_DATE}_
EOF
```

**Disadvantages:**
- Still can have issues with certain characters
- Less explicit than printf
- Harder to maintain

## Files Fixed

### 1. `scripts/create-agent-with-feishu.sh`

**Changed:**
```bash
# OLD (using heredoc - FAILED)
cat > "$WORKSPACE_DIR/IDENTITY.md" << EOF
_Role: ${ROLE}_
_Created: ${CREATION_DATE}_
EOF

# NEW (using printf - WORKS)
printf '%s\n' \
  "_Role: ${ROLE}_" \
  "_Created: ${CREATION_DATE}_" \
  "_Feishu App: ${FEISHU_APP_ID}_" \
  "_Feishu Account: ${FEISHU_ACCOUNT_ID}_" \
  > "$WORKSPACE_DIR/IDENTITY.md"
```

**Applied to:**
- `MEMORY.md` creation (Step 5/8)
- `memory/YYYY-MM-DD.md` creation (Step 5/8)
- `IDENTITY.md` creation (Step 5/8)

### 2. `scripts/create-agent.sh`

Same changes applied to:
- `MEMORY.md` creation
- `memory/YYYY-MM-DD.md` creation
- `IDENTITY.md` creation

## Pre-computation Strategy

To further avoid expansion issues, all variables are pre-computed at the start:

```bash
# Pre-compute all variables to avoid expansion issues
ROLE_DISPLAY="${ROLE//-/ }"
CREATION_DATE=$(date +%Y-%m-%d)
TODAY=$(date +%Y-%m-%d)
WORKSPACE_PATH_ESCAPED="\`~/.openclaw/workspace_${ROLE}\`"
```

**Benefits:**
- Variables are computed once, used consistently
- No inline command substitution in heredocs/printf
- Easier to debug (all values visible in one place)
- Prevents timing issues (e.g., date changing between calls)

## Testing

### Test Case 1: coding-assistant (with Feishu)
```bash
./create-agent-with-feishu.sh \
  --role coding-assistant \
  --feishu-app-id cli_code9876543210 \
  --feishu-app-secret test_secret
```

**Result:** ✅ All variables expanded correctly
```markdown
_Role: coding-assistant_
_Created: 2026-04-04_
_Feishu App: cli_code9876543210_
_Feishu Account: coding-assistant-feishu-account_
```

### Test Case 2: test-agent3 (without Feishu)
```bash
./create-agent.sh --role test-agent3
```

**Result:** ✅ All variables expanded correctly
```markdown
_Role: test-agent3_
_Created: 2026-04-04_
_Feishu App: (not configured)_
```

## Best Practices Learned

### ✅ DO:
1. Use `printf '%s\n'` for multi-line file creation with variables
2. Pre-compute all variables at script start
3. Use `${VAR}` syntax for clarity
4. Test with various role names (with/without hyphens)
5. Verify output immediately after creation

### ❌ DON'T:
1. Use heredoc with variables followed by underscores
2. Rely on `$VAR_` syntax (ambiguous)
3. Use inline command substitution in heredocs
4. Assume heredoc expansion works like echo

## Verification Checklist

After creating an agent, verify:

- [ ] `IDENTITY.md` contains actual role name (not `$ROLE`)
- [ ] `IDENTITY.md` contains actual date (not `$CREATION_DATE`)
- [ ] `MEMORY.md` contains agent-specific info
- [ ] No literal `$` symbols in generated files
- [ ] All variables expanded consistently

## Related Issues

- GitHub Issue: [If applicable]
- Stack Overflow: [Bash heredoc variable expansion]
- Bash Manual: [GNU Bash - Here Documents]

## Version History

- **v2.2** (2026-04-04): Complete rewrite using printf
- **v2.1** (2026-04-04): Attempted fix with `${VAR}_` syntax (failed)
- **v2.0** (2026-04-04): Initial heredoc implementation (failed)
