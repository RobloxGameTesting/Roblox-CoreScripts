local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent
local React = require(parent.React)

local calculateItemWidth = require(CollectionViews.calculateItemWidth)
local RoactUtils = require(parent.RoactUtils)
local useStore = RoactUtils.Hooks.RoactRodux.useStore

local function getItemSize(p: number, p2: number, p3: number, x: number, p4: number, callback, p5: number?): Vector2 -- 1 equivalent call inferred from this helper
	local x2 = calculateItemWidth(p, p2, p3, x, p4, p5)
	local y = callback(x2)
	return Vector2.new(x2, y)
end

local function useCollectionSizeBindings(
	p: number,
	p2: number,
	p3: number,
	p4: number,
	callback,
	callback2,
	p5: number?
)
	local store = useStore()
	local state, setState = React.useBinding(Vector2.zero)
	if state:getValue() == Vector2.zero then
		setState(store:getState().ScreenSize)
	end

	local state2, setState2 = React.useBinding(
		getItemSize(
			p,
			p2,
			p3,
			state:getValue() and state:getValue().X or 0,
			p4,
			callback,
			p5
		)
	)

	local state3, setState3 = React.useState(nil)
	local callback3 = React.useCallback(
		function(guiObject)
			local absoluteSize = guiObject.AbsoluteSize
			if absoluteSize.X == 0 then
				return
			end

			if callback2 then
				callback2(absoluteSize)
			end
			setState(absoluteSize)

			local itemSize = getItemSize(p, p2, p3, absoluteSize and absoluteSize.X or 0, p4, callback, p5) -- inferred equivalent call

			setState2(itemSize)
		end,
		{
			p,
			p2,
			p3,
			p4,
			callback,
			callback2,
			p5,
		}
	)

	React.useEffect(function()
		if state3 then
			callback3(state3)
		end
	end, { callback3, state3 })

	return state2, state, callback3, setState3
end

return useCollectionSizeBindings