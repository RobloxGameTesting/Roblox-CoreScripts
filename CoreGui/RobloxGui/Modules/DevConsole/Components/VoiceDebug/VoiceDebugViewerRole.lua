local ShouldShowVoiceDebugRoleViews = require(script.Parent.Parent.ShouldShowVoiceDebugRoleViews)
local GetFFlagDevConsoleVoiceDebugRoleSwitcher = require(script.Parent.Parent.GetFFlagDevConsoleVoiceDebugRoleSwitcher)

local dict = {
	player = { "player" },
	creator = { "player", "creator" },
	builder = { "player", "creator", "builder" },
}

local function isRoleView(kind: string?): boolean
	if not ShouldShowVoiceDebugRoleViews() then
		return false
	end
	return kind == "player" or kind == "creator"
end

local function resolveTabRole(value: string?): string
	if not ShouldShowVoiceDebugRoleViews() then
		return "builder"
	end
	return value or "builder"
end

local function permittedRoles(value: string?)
	if not GetFFlagDevConsoleVoiceDebugRoleSwitcher() then
		return {}
	end
	return dict[value or "builder"] or { "player" }
end

local function isPermitted(value: string?, p: string?): boolean -- 1 equivalent call inferred from this helper
	if not GetFFlagDevConsoleVoiceDebugRoleSwitcher() then
		return false
	end
	if p == nil then
		return false
	end
	return table.find(permittedRoles(value), p) ~= nil
end

local function resolveViewerRole(value: string?, p: string?): string?
	if not GetFFlagDevConsoleVoiceDebugRoleSwitcher() then
		return nil
	elseif isPermitted(value, p) then -- inferred equivalent call
		return p
	end
	return value
end

return {
	Player = "player",
	Creator = "creator",
	Builder = "builder",
	isRoleView = isRoleView,
	resolveTabRole = resolveTabRole,
	permittedRoles = permittedRoles,
	isPermitted = isPermitted,
	resolveViewerRole = resolveViewerRole,
}