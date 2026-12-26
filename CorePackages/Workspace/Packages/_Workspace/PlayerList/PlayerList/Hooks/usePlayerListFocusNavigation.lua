local GuiService = game:GetService("GuiService")

local Package = script.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useFocusGuiObject = ReactFocusNavigation.useFocusGuiObject

local FocusNavHelper = require(Package.Common.FocusNavHelper)

local LeaderboardStore = require(parent.LeaderboardStore)

local Constants = require(Package.Common.Constants)

local function usePlayerListFocusNavigation()
	local focusGuiObject = useFocusGuiObject()

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local ref3 = React.useRef({})

	local callback = React.useCallback(function(a, b)
		local nextPlayerInstance = FocusNavHelper.getNextPlayerInstance(ref3.current, a, b)

		if nextPlayerInstance then
			focusGuiObject(nextPlayerInstance.object)
		else
			focusGuiObject(ref.current)
		end
	end, {})

	local getFocus = React.useCallback(function()
		if ref2.current and ref2.current ~= Constants.SELECTED_TITLE_PLAYER_ID then
			for _, v in ref3.current do
				for _, player in v.players do
					if player.userId == ref2.current then
						focusGuiObject(player.object)
						return
					end
				end
			end
		end

		if ref.current then
			focusGuiObject(ref.current)
			return
		end

		local firstPlayerInstance = FocusNavHelper.getFirstPlayerInstance(ref3.current)
		if firstPlayerInstance then
			focusGuiObject(firstPlayerInstance.object)
		end
	end, {})

	local callback2 = React.useCallback(function(key)
		return function(userId: number, object, order)
			if not object or not ref3.current[key] then
				return
			end

			ref3.current[key].players[userId] = {
				userId = userId,
				object = object,
				order = order,
			}
		end
	end, {})

	local callback3 = React.useCallback(function(key)
		return function(key2: number)
			local entry = ref3.current[key]
			if not entry then
				return
			end

			local player = entry.players[key2]
			if not player then
				return
			end

			if GuiService.SelectedCoreObject == player.object then
				callback(player, key)
			end

			ref3.current[key].players[key2] = nil
		end
	end, {})

	local registerTeamInstance = React.useCallback(function(teamId, order)
		local v = {
			teamId = teamId,
			order = order,
			players = {},
			registerPlayerInstance = callback2(teamId),
			unregisterPlayerInstance = callback3(teamId),
		}

		ref3.current[teamId] = v

		return v
	end, {})

	local unregisterTeamInstance = React.useCallback(function(key)
		ref3.current[key] = nil
	end, {})

	local setTitlePlayerInstance = React.useCallback(function(current)
		ref.current = current
	end, {})

	local setSelectedPlayerId = React.useCallback(function(current: number?)
		ref2.current = current
	end, {})

	local cleanup = React.useCallback(function(flag: boolean?)
		if flag then
			focusGuiObject(nil)
		end

		ref.current = nil
		ref2.current = nil
		ref3.current = {}
	end, {})

	return React.useMemo(
		function()
			return {
				getFocus = getFocus,
				registerTeamInstance = registerTeamInstance,
				unregisterTeamInstance = unregisterTeamInstance,
				setTitlePlayerInstance = setTitlePlayerInstance,
				setSelectedPlayerId = setSelectedPlayerId,
				cleanup = cleanup,
			}
		end,
		{
			getFocus,
			registerTeamInstance,
			unregisterTeamInstance,
			setTitlePlayerInstance,
			setSelectedPlayerId,
			cleanup,
		}
	)
end

return usePlayerListFocusNavigation