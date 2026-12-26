local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local GetScrollingFrameStore = require(PeopleReactView.Stores.GetScrollingFrameStore)

local function useScrollingFrameStore(scrollingFrame)
	local signalState = SignalsReact.useSignalState(GetScrollingFrameStore)
	local ref = React.useRef(false)

	if not ref.current and scrollingFrame then
		signalState.setScrollingFrame(scrollingFrame)
		ref.current = true
	end

	React.useEffect(function()
		return function()
			signalState.cleanUp()
		end
	end, { signalState })

	return signalState
end

return useScrollingFrameStore