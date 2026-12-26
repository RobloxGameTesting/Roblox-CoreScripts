local IdentityRoleTypes = require(script.Parent.IdentityRoleTypes)

local text = string.rep("A", 40)

local roles = {
	{ displayText = "VIP", color = Color3.fromHex("0D69AC") },
	{ displayText = "CCCCCCCCCCCCCCCC", color = Color3.fromHex("4B974B") },
	{ displayText = "Shadow Ninja yolos", color = Color3.fromHex("393B3D") },
	{ displayText = '<b>Boss</b> & "Co"', color = Color3.fromHex("F5CD30") },
	{ displayText = string.rep("W", 48), color = Color3.fromHex("C4281C") },
	{ displayText = "管理员", color = Color3.fromHex("6E3CBE") },
	{ displayText = "مشرف", color = Color3.fromHex("00A2FF") },
	{ displayText = "🔥 On Fire 🔥", color = Color3.fromHex("FF8800") },
	{ displayText = "X", color = Color3.fromHex("FFFFFF") },
	{ displayText = "Night", color = Color3.fromHex("000000") },
	{ displayText = "  padded  ", color = Color3.fromHex("808080") },
	{ displayText = "Tab\tNew\nLine", color = Color3.fromHex("393B3D") },
	{ displayText = "Модератор Р", color = Color3.fromHex("393B3D") },
}

local referenceRoles = {
	{ displayText = "Ultimate Monsters", color = Color3.fromHex("393B3D") },
	{ displayText = "Shadow Ninja yolos", color = Color3.fromHex("393B3D") },
}

local function withName(text: string, text2: string): string -- 1 equivalent call inferred from this helper
	local result = string.match(text, "^(<font[^>]*>)")
	if result then
		return `{result}{text2}:</font>`
	end
	return `{text2}:`
end

local function formatPrefix(text2: string)
	return withName(text2, text) -- inferred equivalent call
end

local function getRoles()
	return roles
end

local function getReferenceRoles()
	return referenceRoles
end

return {
	LONG_NAME = text,
	formatPrefix = formatPrefix,
	getRoles = getRoles,
	getReferenceRoles = getReferenceRoles,
}