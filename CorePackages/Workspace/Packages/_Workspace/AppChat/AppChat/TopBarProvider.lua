local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local GetTopBarStore = require(AppChat.Stores.GetTopBarStore)

local function TopBarFromStore(p)
	local screenName = p.screenName
	local render = p.render

	local topBarStore = GetTopBarStore(false)
	local screenTopBar = topBarStore.getScreenTopBar(screenName)
	local signalState = SignalsReact.useSignalState(screenTopBar)

	local result = React.useMemo(function()
		return {
			getScreenTopBar = function(screenName2: string)
				if screenName2 == screenName then
					return signalState
				end
				return topBarStore.getScreenTopBar(screenName2)(false)
			end,
			setScreenTopBar = topBarStore.setScreenTopBar,
		}
	end, { screenName, signalState, topBarStore.getScreenTopBar, topBarStore.setScreenTopBar })

	return render(result)
end

return TopBarFromStore