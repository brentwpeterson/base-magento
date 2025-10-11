# Claude Configuration - cb-magento

This project uses **centralized Claude configuration** located at the CB-Workspace root level.

## 📁 Primary Configuration Location

**All Claude configuration is managed at:**
```
/Users/brent/scripts/CB-Workspace/.claude/
```

## 🔗 Configuration Files

### Commands
- **Location**: `/Users/brent/scripts/CB-Workspace/.claude/commands/`
- **Usage**: All `/command-name` slash commands are defined in the workspace root
- **Scope**: Available across all CB-Workspace projects (cb-requestdesk, cb-magento, cb-shopify, cb-wordpress)

### Settings
- **Location**: `/Users/brent/scripts/CB-Workspace/.claude/settings.local.json`
- **Purpose**: Claude Code IDE settings and preferences
- **Scope**: Workspace-wide configuration

### Context & Documentation
- **Branch Context**: `/Users/brent/scripts/CB-Workspace/.claude/branch-context/`
- **Violations Log**: `/Users/brent/scripts/CB-Workspace/.claude/violations/`
- **Session Saves**: `/Users/brent/scripts/CB-Workspace/.claude/session-saves/`

## 🚨 Important Notes

### Local .claude Directory Policy
- **This directory** (`cb-magento/.claude/`) should remain **minimal**
- **Do NOT duplicate** commands, settings, or violations here
- **Use this space only for** cb-magento-specific documentation if needed

### Adding Commands
To add cb-magento specific commands:
1. Create commands in `/Users/brent/scripts/CB-Workspace/.claude/commands/`
2. Commands are automatically available in all CB-Workspace projects
3. Follow naming convention: `magento-[command-name].md` for Magento-specific commands

### Project Context
For cb-magento specific context and documentation:
- Use `/Users/brent/scripts/CB-Workspace/.claude/branch-context/` with descriptive filenames
- Example: `magento-integration-context.md`

## 🔄 Workflow Integration

When working on cb-magento:
1. **Commands work automatically** - No local configuration needed
2. **Session context** is saved at workspace level
3. **Branch context** is managed centrally
4. **Violations and logs** are tracked workspace-wide

## 📋 Centralized Management Benefits

- ✅ **Consistent commands** across all CB projects
- ✅ **Unified violation tracking** and learning
- ✅ **Shared session management** and context recovery
- ✅ **Single source of truth** for Claude configuration
- ✅ **Easier maintenance** and updates

---

**For cb-magento development, refer to the main workspace Claude configuration.**