local FFlagPlayerSupportSharedFormFields = require(script.Parent.FFlagPlayerSupportSharedFormFields)

local defineFastFlag = game:DefineFastFlag("PlayerSupportAllowCreatorReply", false)

return defineFastFlag and FFlagPlayerSupportSharedFormFields and game:GetEngineFeature("PlayerSupportReplyChoice")