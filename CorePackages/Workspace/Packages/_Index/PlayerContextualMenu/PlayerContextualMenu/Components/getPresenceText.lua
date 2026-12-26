local Types = require(script.Parent.Types)

local function getPresenceText(p)
	if p then
		if p.status == "InGame" or p.status == "InStudio" then
			return p.locationString
		elseif p.status == "Online" then
			return "Online"
		end
		return "Offline"
	end

	return ""
end

return getPresenceText