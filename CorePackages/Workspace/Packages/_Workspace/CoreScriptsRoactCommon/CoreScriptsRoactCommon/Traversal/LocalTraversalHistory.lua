local HttpService = game:GetService("HttpService")
local MemStorageService = game:GetService("MemStorageService")
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")

local useTeleportedPlacesBackHistory2 = game:GetEngineFeature("UseTeleportedPlacesBackHistory2")

local CoreScriptsRoactCommon = script:FindFirstAncestor("CoreScriptsRoactCommon")
local parent = CoreScriptsRoactCommon.Parent

local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)

local Flags = require(script.Parent.Flags)
local FFlagUseLocalTraversalHistory = Flags.FFlagUseLocalTraversalHistory
local FFlagUseTeleportTraversalHistory = Flags.FFlagUseTeleportTraversalHistory

local LocalTraversalHistory = ({})
LocalTraversalHistory.__index = LocalTraversalHistory

function LocalTraversalHistory.new(kind: string?)
	local self = {}
	self._connections = {}
	self._historyKey = ""
	self._history = {}
	self._historySignal, self._setHistorySignal = Signals.createSignal({})

	if kind == nil or kind == "" then
		return setmetatable(self, LocalTraversalHistory)
	end

	local function initLocalHistory()
		self._historyKey = "TraversalHistory" .. kind
		local item = MemStorageService:GetItem(self._historyKey)
		if item and item ~= "" then
			local history = HttpService:JSONDecode(item)
			if typeof(history) == "table" then
				self._history = history
			end
		end

		table.insert(self._history, 1, {
			universeId = tostring(game.GameId),
			placeId = tostring(game.PlaceId),
		})
		MemStorageService:SetItem(self._historyKey, HttpService:JSONEncode(self._history))
		self._setHistorySignal(self._history)
	end
	table.insert(
		self._connections,
		game.Loaded:Connect(function()
			initLocalHistory()
		end)
	)

	return setmetatable(self, LocalTraversalHistory)
end

function LocalTraversalHistory:addHistoryEntry(entry)
	table.insert(self._history, 1, entry)
	self._setHistorySignal(self._history)
end

function LocalTraversalHistory:addHistoryEntries(p)
	local joined = Cryo.List.join(p, self._history)
	self._history = joined
	self._setHistorySignal(self._history)
end

local function getNMostRecent(list, count: number?) -- 4 equivalent calls inferred from this helper
	if count == nil then
		return list
	end
	local result = {}
	for i = 1, count do
		table.insert(result, list[i])
	end
	return result
end

function LocalTraversalHistory:getHistory(count: number?)
	return getNMostRecent(self._history, count) -- inferred equivalent call
end
function LocalTraversalHistory:getUniverseHistorySignal(count: number?)
	return Signals.createComputed(function(p)
		local historySignal = self._historySignal(p)
		local nMostRecent = getNMostRecent(historySignal, count) -- inferred equivalent call
		local universeIds = {}
		for _, v in nMostRecent do
			table.insert(universeIds, v.universeId)
		end
		return universeIds
	end)
end

function LocalTraversalHistory:getUniverseHistory(count: number?)
	local universeIds = {}
	if FFlagUseTeleportTraversalHistory and useTeleportedPlacesBackHistory2 then
		local teleportedUniversesBackHistory = TeleportService:TeleportedUniversesBackHistory()
		teleportedUniversesBackHistory = Cryo.List.map(teleportedUniversesBackHistory, tostring)
		return getNMostRecent(teleportedUniversesBackHistory, count) -- inferred equivalent call
	end

	local nMostRecent = getNMostRecent(self._history, count) -- inferred equivalent call
	for _, v in nMostRecent do
		table.insert(universeIds, v.universeId)
	end

	return universeIds
end

function LocalTraversalHistory:writeHistory()
	MemStorageService:SetItem(self._historyKey, HttpService:JSONEncode(self._history))
end

function LocalTraversalHistory:disconnect()
	for _, connection in self._connections do
		connection:Disconnect()
	end
	self._connections = {}
end

local function getDefaultId(): string -- 1 equivalent call inferred from this helper
	local userId = Players.LocalPlayer and Players.LocalPlayer.UserId or nil

	if userId == nil or userId <= 0 then
		return "Local"
	end
	return tostring(userId)
end

if FFlagUseLocalTraversalHistory or FFlagUseTeleportTraversalHistory then
	LocalTraversalHistory.default = LocalTraversalHistory.new(getDefaultId()) -- inferred equivalent call
else
	LocalTraversalHistory.default = LocalTraversalHistory.new("")
end

return LocalTraversalHistory