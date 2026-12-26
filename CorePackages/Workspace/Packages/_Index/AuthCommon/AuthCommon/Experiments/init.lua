local useAuthEntryVariant = require(script.useAuthEntryVariant)
local AuthEntryIxpGate = require(script.AuthEntryIxpGate)

return {
	AuthEntryIxpGate = AuthEntryIxpGate,
	enrolledInLuafiedRecoveryExperiment = require(script.enrolledInLuafiedRecoveryExperiment),
	AuthEntryVariant = useAuthEntryVariant.AuthEntryVariant,
	resolveAuthEntryVariant = useAuthEntryVariant.resolveAuthEntryVariant,
	useAuthEntryVariant = useAuthEntryVariant.useAuthEntryVariant,
}