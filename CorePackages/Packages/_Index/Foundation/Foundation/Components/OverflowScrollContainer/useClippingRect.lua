local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Wrappers = require(Foundation.Utility.Wrappers)
local Connection = Wrappers.Connection
local Instance = Wrappers.Instance
local Signal = Wrappers.Signal

local function useClippingRect(p)
	local state, setState = React.useBinding(Rect.new(Vector2.zero, Vector2.zero))

	local state2, setState2 = React.useState(true)

	React.useEffect(function()
		local current = p.current
		if not current or not current:IsA("GuiObject") then
			return
		end

		local guiObject
		local parent = current.Parent
		while parent do
			if parent:IsA("GuiObject") and parent.ClipsDescendants then
				guiObject = parent
				break
			end
			parent = parent.Parent
		end
		setState2(guiObject ~= nil)

		if not guiObject then
			guiObject = current
		end

		local function update() -- 1 equivalent call inferred from this helper
			if guiObject then
				local absolutePosition = current.AbsolutePosition
				setState(
					Rect.new(
						guiObject.AbsolutePosition - absolutePosition,
						guiObject.AbsolutePosition + guiObject.AbsoluteSize - absolutePosition
					)
				)
			end
		end

		local list = { Signal.Connect(Instance.GetPropertyChangedSignal(current, "AbsolutePosition"), update) }
		if guiObject then
			table.insert(
				list,
				Signal.Connect(Instance.GetPropertyChangedSignal(guiObject, "AbsolutePosition"), update)
			)

			table.insert(
				list,
				Signal.Connect(Instance.GetPropertyChangedSignal(guiObject, "AbsoluteSize"), update)
			)
		end
		update() -- inferred equivalent call

		return function()
			for _, item in list do
				Connection.Disconnect(item)
			end
		end
	end, {})

	return state, state2
end

return useClippingRect