local KeycodeMappings = require(script.Parent.KeycodeMappings)
local Platform = require(script.Parent.Platform)
local getInputPlatform = require(script.Parent.getInputPlatform)

local function getBuilderIconForKeycode(p)
	local inputPlatform = getInputPlatform()
	local name = p.Name
	local entry = KeycodeMappings[inputPlatform][name]
	if entry then
		return entry
	end

	assert(KeycodeMappings[Platform.Default][name], `{name} has no associated BuilderIcon`)
	return KeycodeMappings[Platform.Default][name]
end

return getBuilderIconForKeycode