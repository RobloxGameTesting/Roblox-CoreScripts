local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local RobloxAppEnums = require(parent.RobloxAppEnums)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local React = require(parent.React)
local getSduiFeedStore = require(ServerDrivenUi.DataStore.getSduiFeedStore)
local getItemCollectionKey = require(ServerDrivenUi.DataStore.getItemCollectionKey)
local SduiFeedStoreTypes = require(ServerDrivenUi.DataStore.SduiFeedStoreTypes)

local FFlagLuaAppFixInlineSignalsReactPattern = require(parent.SharedFlags).FFlagLuaAppFixInlineSignalsReactPattern

local function useSduiItemCollectionSignal(p, p2, p3: number, p4: string?)
	local itemCollectionKey = getItemCollectionKey(p2, p3)
	local v = p4 or p

	local signalState

	if FFlagLuaAppFixInlineSignalsReactPattern then
		local callback = React.useCallback(
			function(p)
				local sduiFeedStore = getSduiFeedStore(v)

				local itemCollection = sduiFeedStore.getItemCollection(itemCollectionKey, true)
				return itemCollection(p)
			end,
			{
				itemCollectionKey,
				v,
			}
		)
		signalState = SignalsReact.useSignalState(callback)
	else
		signalState = SignalsReact.useSignalState(function(p)
			local sduiFeedStore = getSduiFeedStore(v)

			local itemCollection = sduiFeedStore.getItemCollection(itemCollectionKey, true)
			return itemCollection(p)
		end)
	end
	return signalState
end

return useSduiItemCollectionSignal