local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local ViewRecycler = require(parent.ViewRecycler)

local RecycledFeedConstants = require(script.Parent.RecycledFeedConstants)
local RecycledFeedRowContext = require(script.Parent.RecycledFeedRowContext)
local RecycledFeedTypes = require(script.Parent.RecycledFeedTypes)

local function useRecycledFeedRowViewModel(p)
	local signalState = SignalsReact.useSignalState(p.itemSignal)
	local recyclingIndex = ViewRecycler.useRecyclingIndex()
	local layoutOrder = SignalsReact.useSignalState(recyclingIndex)
	local recycledFeedRow = React.useContext(RecycledFeedRowContext)
	local onRowCommitted = recycledFeedRow.onRowCommitted
	local ref = React.useRef(nil)

	local item = recycledFeedRow.itemsByKey[signalState.key]
	local rowView = recycledFeedRow.rowViews[signalState.kind]

	local flag = item ~= nil and item.kind == signalState.kind
	local v = flag and rowView == nil
	local v2 = flag and rowView ~= nil
	local payload = if v2 then item.payload else nil
	React.useEffect(function()
		if v then
			warn(`RecycledFeed: no row view for kind "{signalState.kind}"`)
		end
	end, { v, signalState.kind })

	React.useLayoutEffect(function()
		local current = ref.current
		if current ~= nil then
			current:SetAttribute(RecycledFeedConstants.ROW_KEY_ATTRIBUTE, signalState.key)
		end
	end, { signalState.key })

	React.useEffect(function()
		onRowCommitted()
	end, { signalState.key, onRowCommitted, payload })

	local clearRemovedRows = item == nil and recycledFeedRow.clearRemovedRows
	local ref2 = React.useRef(nil)
	local result = React.useMemo(function()
		if v2 then
			return (React.createElement(rowView, {
				itemKey = signalState.key,
				payload = payload,
			}))
		end
		if clearRemovedRows then return nil end
		return ref2.current
	end, { v2, clearRemovedRows, signalState.key, rowView, payload })
	ref2.current = result

	return {
		name = signalState.key,

		layoutOrder = layoutOrder or 0,
		frameRef = ref,
		content = result,
	}
end

return useRecycledFeedRowViewModel