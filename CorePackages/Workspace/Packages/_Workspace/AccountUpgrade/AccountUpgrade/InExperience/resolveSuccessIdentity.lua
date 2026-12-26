local function isBlank(kind: string?): boolean -- 2 equivalent calls inferred from this helper
	return kind == nil or kind == ""
end

local function resolveSuccessIdentity(p, p2)
	local username = if p and not isBlank(p.username) then p.username else nil -- inferred equivalent call
	local username2 = username or p2.username or ""

	local didUsernameChange = username ~= nil and username ~= p2.username

	local displayName = if p then p.displayName else nil
	if isBlank(displayName) then -- inferred equivalent call
		displayName = if didUsernameChange then username2 else p2.displayName
	end

	return {
		username = username2,
		displayName = displayName,
		didUsernameChange = didUsernameChange,
	}
end

return resolveSuccessIdentity