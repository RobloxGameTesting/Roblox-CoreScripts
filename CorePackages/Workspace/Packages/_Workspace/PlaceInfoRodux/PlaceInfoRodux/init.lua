local flags = {
	FFlagUsePlaceInfoController = game:DefineFastFlag("UsePlaceInfoController2", false),
	FFlagUseUniverseVotesController = game:DefineFastFlag("UseUniverseVotesController", false),
}

return {
	Actions = require(script.Actions),
	Flags = flags,
	Models = require(script.Models),
	PlaceInfoController = if flags.FFlagUsePlaceInfoController then require(script.PlaceInfoController) else nil,

	UniverseVotesController =
		if flags.FFlagUseUniverseVotesController then require(script.UniverseVotesController) else nil,

	Reducers = require(script.Reducers),
	Thunks = require(script.Thunks),
}