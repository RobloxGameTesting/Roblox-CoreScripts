local GetFFlagIsSquadEnabled = require(script.Parent.GetFFlagIsSquadEnabled)
local defineFastFlag = game:DefineFastFlag("SquadAppChatRTNFixWithSquadMainFlag", false)

if defineFastFlag then
	return (GetFFlagIsSquadEnabled())
end
return (game:DefineFastFlag("SquadAppChatRTNFix", false))