local AppLifecycleObserverService = game:GetService("AppLifecycleObserverService")

local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local BuildContentRating = require(parent.DataHydration.BuildContentRating)
local DataHydration = require(parent.DataHydration)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local function useSuggestedContentRatingAttention(p: number?, flag: boolean?, p2): boolean
	local buildContentRatingStore = BuildContentRating.getBuildContentRatingStore(false)

	local v = if p ~= nil and p > 0 then p else nil

	local flag2 = flag ~= false
	local v2 = p2 or AppLifecycleObserverService
	local state, setState = React.useState(nil)

	local callback = React.useCallback(function()
		if v ~= nil and buildContentRatingStore.getRating(v).status(false) == DataHydration.DataStatus.Ready then
			setState(v)
		end
	end, { buildContentRatingStore, v })

	local ref = React.useRef(false)
	React.useEffect(function()
		local onHideConnection = v2.OnHide:Connect(function()
			ref.current = true
		end)
		local onUnhideConnection = v2.OnUnhide:Connect(function()
			ref.current = false
		end)
		return function()
			onHideConnection:Disconnect()
			onUnhideConnection:Disconnect()
		end
	end, { v2 })

	React.useEffect(function()
		local v3 = v
		if v3 == nil or not flag2 then
			return nil
		end
		local fn = if ref.current then nil else buildContentRatingStore.observeInChat(v3)
		local fn2
		local onHideConnection = v2.OnHide:Connect(function()
			if fn ~= nil then
				fn()
				fn = nil
			end
		end)

		local onUnhideConnection = v2.OnUnhide:Connect(function()
			if fn == nil then
				fn = buildContentRatingStore.observeInChat(v3)
			end
			if fn2 ~= nil then
				fn2()
			end
			fn2 = buildContentRatingStore.refresh(v3, callback)
		end)
		return function()
			onHideConnection:Disconnect()
			onUnhideConnection:Disconnect()
			if fn ~= nil then
				fn()
			end
			if fn2 ~= nil then
				fn2()
			end
		end
	end, { buildContentRatingStore, v, flag2, v2, callback })

	local ref2 = React.useRef(nil)
	React.useEffect(function()
		setState(nil)
		ref2.current = if v ~= nil then buildContentRatingStore.getRating(v).data(false) else nil
	end, { buildContentRatingStore, v })

	React.useEffect(function()
		if v == nil or not flag2 or ref.current then
			return nil
		end
		return buildContentRatingStore.refresh(v, callback)
	end, { buildContentRatingStore, v, flag2, callback })

	local rating = React.useMemo(function()
		return buildContentRatingStore.getRating(if v ~= nil then v else 0)
	end, { buildContentRatingStore, v })
	local signalState = SignalsReact.useSignalState(rating.data)

	React.useEffect(function()
		if signalState ~= nil and signalState ~= ref2.current and rating.data(false) == signalState then
			callback()
		end
	end, { signalState, rating, callback })
	local signalState2 = SignalsReact.useSignalState(buildContentRatingStore.getIsForbidden)

	return v ~= nil
		and state == v
		and signalState2[v] ~= true
		and signalState ~= nil
		and signalState.state == "ready"
		and not signalState.viewed
end

return useSuggestedContentRatingAttention