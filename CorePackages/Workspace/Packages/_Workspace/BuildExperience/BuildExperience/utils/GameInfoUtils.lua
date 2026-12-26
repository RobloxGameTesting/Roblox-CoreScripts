local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local DataHydration = require(parent.DataHydration)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local function useGameInfo(p: number?)
	local text = if p ~= nil then tostring(p) else nil
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if text == nil then
				return nil
			end

			return DataHydration.Game.getGameInfoStore(p).getAndFetchGameInfo(text).data(p)
		end)
	end, { text })

	return SignalsReact.useSignalState(computed)
end

local function isGameInfoReady(p): boolean
	return p ~= nil and not p.isUnavailable
end

local function getGameInfoName(p) -- 1 equivalent call inferred from this helper
	if p == nil or p.isUnavailable or typeof(p.name) ~= "string" or p.name == "" then
		return nil
	end

	return p.name
end

local function isTitleDescriptionReady(p): boolean
	return getGameInfoName(p) ~= nil -- inferred equivalent call
end

return {
	useGameInfo = useGameInfo,
	isGameInfoReady = isGameInfoReady,
	getGameInfoName = getGameInfoName,
	isTitleDescriptionReady = isTitleDescriptionReady,
}