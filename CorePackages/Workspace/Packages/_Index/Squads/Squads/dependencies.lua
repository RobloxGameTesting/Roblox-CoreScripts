local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent

local React = require(parent.React)
local RoduxSquads = require(parent.RoduxSquads)
local Http = require(parent.SquadsCore.Http)
local SquadsCoreRoduxSquads = require(parent.SquadsCore.RoduxSquads)

local RoduxNetworking = require(parent.SquadsCore.Http).RoduxNetworking

return {
	Cryo = require(parent.Cryo),
	Foundation = require(parent.Foundation),
	Hooks = {
		dependencyArray = require(parent.RoactUtils).Hooks.dependencyArray,
		useCurrentSquadSelector = RoduxSquads.Hooks.useCurrentSquadSelector,
		useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch,
		useEffectOnce = require(parent.RoactUtils).Hooks.useEffectOnce,
		useLocalization = require(parent.Localization).Hooks.useLocalization,
		usePrevious = require(parent.RoactUtils).Hooks.usePrevious,
		useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector,
		useStore = require(parent.RoactUtils).Hooks.RoactRodux.useStore,
	},
	LuauPolyfill = require(parent.LuauPolyfill),
	React = React,
	Roact = require(parent.Roact),
	RoactRodux = require(parent.RoactRodux),
	Rodux = require(parent.Rodux),
	RoduxNetworking = RoduxNetworking,
	SharedFlags = require(parent.SharedFlags),
	SocialExperiments = require(parent.SocialExperiments),
	t = require(parent.t),
	useNavigation = require(parent.Navigation).useNavigation,

	RoduxPresence = Http.RoduxPresence,
	RoduxSquads = SquadsCoreRoduxSquads,
	NetworkingSquads = Http.NetworkingSquads,
	UserBlockingRodux = Http.UserBlockingRodux,
	UserBlockingNetworking = Http.UserBlockingNetworking,
}