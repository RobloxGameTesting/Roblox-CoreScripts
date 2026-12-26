local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")

local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local Cryo = require(parent2.Cryo)
local React = require(parent2.React)
local RoactGamepad = require(parent2.RoactGamepad)
local useStyle = require(parent.Core.Style.useStyle)

local CursorContext = require(script.Parent.CursorContext)
local CursorComponent = require(script.Parent.CursorComponent)
local CursorType = require(script.Parent.CursorType)

local function fn(udim: UDim, p: number, p2: number): string -- 1 equivalent call inferred from this helper
	return string.format("%f %f %f %f", udim.Scale, udim.Offset, p, p2)
end

local function fn2(text: string)
	local scale = math.huge
	local v = math.huge
	local v2 = math.huge
	local v3 = math.huge

	for k, v4 in string.split(text, " ") do
		local number = tonumber(v4)
		if number ~= nil then
			if k == 1 then
				scale = number
			elseif k == 2 then
				v = number
			elseif k == 3 then
				v2 = number
			elseif k == 4 then
				v3 = number
			end
		end
	end
	assert(
		scale ~= math.huge and v ~= math.huge and v2 ~= math.huge and v3 ~= math.huge,
		"Error! Not all parameters are decoded."
	)

	local udim = UDim.new(scale, math.max(0, v + v2))

	return udim, v2, v3
end

local function CursorProvider(p)
	local state, setState = React.useState({})
	local state2, setState2 = React.useState({})
	local ref = React.createRef()
	local state3, setState3 = React.useState(nil)
	local refCache = RoactGamepad.useRefCache()
	local tokens = useStyle().Tokens

	local function getCursor(udim: UDim?, p: number?, p2: number?)
		warn("UIBlox's SelectionCursor is deprecated and should not be used anymore.")

		local udim_2 = UDim.new(0, 0)
		if udim ~= nil then
			udim_2 = udim
		end
		local v

		if p2 ~= nil then
			assert(p2 > 0, "Error! borderWidth should be larger than 0.")
			v = p2
		else
			v = tokens.Stroke.Thick
		end

		local v2 = if p ~= nil then p - v else tokens.Size.Size_150 - v
		local key = fn(udim_2, v2, v) -- inferred equivalent call
		if state[key] == nil then
			setState(Cryo.Dictionary.join(state, { [key] = true }))
		end

		return refCache[key]
	end

	local function getCursorByType(key)
		assert(
			CursorType.isEnumValue(key),
			("Error! expected a CursorType enum, got %s"):format(tostring(key))
		)

		warn("UIBlox's SelectionCursor is deprecated and should not be used anymore.")

		if state2[key] == nil then
			setState2(Cryo.Dictionary.join(state2, { [key] = true }))
		end

		return refCache[key]
	end

	local function fn3()
		local children = {}

		for k, _ in pairs(state) do
			local isVisible = refCache[k] ~= nil and state3 ~= nil and refCache[k].current == state3
			local cornerRadius, offset, borderWidth = fn2(k)

			children[k] = React.createElement(CursorComponent, {
				ref = refCache[k],
				isVisible = isVisible,
				cornerRadius = cornerRadius,
				offset = offset,
				borderWidth = borderWidth,
			})
		end

		for k, _ in pairs(state2) do
			local rawValue = k.rawValue()
			local isVisible = refCache[k] ~= nil and state3 ~= nil and refCache[k].current == state3

			children[k] = React.createElement(rawValue, {
				ref = refCache[k],
				isVisible = isVisible,
			})
		end

		return children
	end

	React.useEffect(function()
		if ref.current == nil or not ref.current:IsDescendantOf(game) then
			return
		end

		local isDescendant = ref.current:IsDescendantOf(CoreGui)

		local function setUpSelectionImageObjectConnection()
			if isDescendant then
				return GuiService:GetPropertyChangedSignal("SelectedCoreObject"):Connect(function()
					if GuiService.SelectedCoreObject == nil then
						setState3(nil)
					else
						setState3(GuiService.SelectedCoreObject.SelectionImageObject)
					end
				end)
			end
			return GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
				if GuiService.SelectedObject == nil then
					setState3(nil)
				else
					setState3(GuiService.SelectedObject.SelectionImageObject)
				end
			end)
		end

		local connection = setUpSelectionImageObjectConnection()
		local ancestryChangedConnection = ref.current.AncestryChanged:Connect(function()
			connection:Disconnect()
			connection = setUpSelectionImageObjectConnection()
		end)

		return function()
			connection:Disconnect()
			ancestryChangedConnection:Disconnect()
		end
	end, {})

	return React.createElement(
		CursorContext.Provider,
		{
			value = {
				getCursor = getCursor,
				getCursorByType = getCursorByType,
			},
		},
		Cryo.Dictionary.join({
			InvisibleContainer = React.createElement("Frame", {
				Size = UDim2.new(0, 0, 0, 0),
				Visible = false,
				ref = ref,
			}, fn3()),
		}, p.children)
	)
end

return CursorProvider