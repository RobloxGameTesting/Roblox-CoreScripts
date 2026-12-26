local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local default = require(parent.LinkingProtocol).LinkingProtocol.default
local React = require(parent.React)

local function useInExpOpenLink()
	return React.useCallback(function(kind: string)
		if kind ~= nil and kind ~= "" then
			default:openURL(kind)
		end
	end, {})
end

return useInExpOpenLink