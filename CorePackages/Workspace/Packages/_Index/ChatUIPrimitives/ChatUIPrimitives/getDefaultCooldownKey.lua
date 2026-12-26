local Types = require(script.Parent.UniversalMessage.Types)

local function getDefaultCooldownKey(p): string?
	if p.kind == "preset" then
		return "preset"
	end
	return nil
end

return getDefaultCooldownKey