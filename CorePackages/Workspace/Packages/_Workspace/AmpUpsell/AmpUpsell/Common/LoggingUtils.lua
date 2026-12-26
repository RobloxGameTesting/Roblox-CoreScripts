local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent

local LoggingProtocol = require(parent.LoggingProtocol)
local default = LoggingProtocol.default

local defineFastFlag = game:DefineFastFlag("EnableAmpUpsellLogging", false)

local LoggingUtils = {}

function LoggingUtils.logEventOnceIfEnabled(p: string)
	if defineFastFlag then
		default:logEventOnce(p)
	end
end

return LoggingUtils