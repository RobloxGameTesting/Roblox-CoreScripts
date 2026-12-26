local PeopleService = script:FindFirstAncestor("PeopleService")
local parent = PeopleService.Parent

local Players = game:GetService("Players")

local Signals = require(parent.Signals)
local BlockingUtility = require(parent.BlockingUtility)

local Constants = require(PeopleService.Constants)

local PeopleBlockingModalManager = require(PeopleService.Integration.PeopleBlockingModalManager)
local PeopleAnalyticsManager = require(PeopleService.Analytics.PeopleAnalyticsManager)

local Flags = require(PeopleService.Flags)
local GetFFlagAddPeoplePageCardLayout = Flags.GetFFlagAddPeoplePageCardLayout

local function createPeopleBlockStatusStore()
	local dict = {}

	local connection

	local function getPlayerBlockStatus(key: number)
		if not key then
			return Signals.createSignal(false)
		end

		if dict[key] then
			return dict[key].getter
		end

		local isPlayerBlockedByUserId = BlockingUtility:IsPlayerBlockedByUserId(key)

		local signal, setter = Signals.createSignal(isPlayerBlockedByUserId)

		dict[key] = {
			getter = signal,
			setter = setter,
		}

		return signal
	end

	local function onBlockStatusChanged(key: number, flag: boolean)
		if dict[key] then
			dict[key].setter(flag)
		end
	end

	local function blockPlayer(player, p: string?)
		local functions = {
			onBlockingSuccess = function()
				if dict[player.UserId] then
					dict[player.UserId].setter(true)
				end
			end,
		}

		local modal = PeopleBlockingModalManager.openModal(
			player,
			if GetFFlagAddPeoplePageCardLayout() then p else Constants.ANALYTICS.IN_GAME_MENU_NAME,
			functions
		)
		if modal then
			modal:catch(function(err)
				warn("Block modal promise error:", err)
			end)
		end
	end

	local function unblockPlayer(player, p: string?)
		if not player then
			return
		end

		local unblockPlayerAsync = BlockingUtility:UnblockPlayerAsync(player)

		if unblockPlayerAsync then
			local localPlayer = Players.LocalPlayer
			if localPlayer then
				PeopleAnalyticsManager:trackUnblockUser(
					player.UserId,
					localPlayer.UserId,
					if GetFFlagAddPeoplePageCardLayout() then p else nil
				)
			end

			if dict[player.UserId] then
				dict[player.UserId].setter(false)
			end
		end
	end

	local function initializeBlockStatusListener() -- 1 equivalent call inferred from this helper
		local blockedStatusChangedEvent = BlockingUtility:GetBlockedStatusChangedEvent()
		connection = blockedStatusChangedEvent:Connect(onBlockStatusChanged)
	end

	local function cleanup()
		if connection then
			connection:Disconnect()
			connection = nil
		end

		dict = {}
	end

	initializeBlockStatusListener() -- inferred equivalent call

	return {
		getPlayerBlockStatus = getPlayerBlockStatus,
		unblockPlayer = unblockPlayer,
		blockPlayer = blockPlayer,
		cleanup = cleanup,
	}
end

return createPeopleBlockStatusStore()