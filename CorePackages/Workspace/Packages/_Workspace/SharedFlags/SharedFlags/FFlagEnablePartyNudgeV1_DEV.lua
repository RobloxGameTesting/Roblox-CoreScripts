local GetFFlagIsSquadEnabled = require(script.Parent.GetFFlagIsSquadEnabled)
local defineFastFlag = game:DefineFastFlag("EnablePartyNudgeV1_DEV", false)

return defineFastFlag and GetFFlagIsSquadEnabled()