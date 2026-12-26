local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local coreGui = require(Foundation.Utility.Wrappers).Services.CoreGui
local guiService = require(Foundation.Utility.Wrappers).Services.GuiService

local Dash = require(parent.Dash)
local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)
local useRefCache = ReactUtils.useRefCache
local isPluginSecurity = require(Foundation.Utility.isPluginSecurity)

local Cursor = require(script.Parent.Cursors.Cursor)
local CursorComponent = require(script.Parent.CursorComponent)
local CursorContext = require(script.Parent.CursorContext)
local CursorType = require(Foundation.Enums.CursorType)
local KeyUtilities = require(script.Parent.KeyUtilities)

local ColorNamespace = require(Foundation.Enums.ColorNamespace)

local Types = require(Foundation.Components.Types)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function CursorProvider(props)
	local mountedCursors, setMountedCursors = React.useState({})
	local ref = React.useRef(nil)
	local state, setState = React.useState(nil)
	local refCache = useRefCache()
	local tokens = useTokens()

	local value = React.useMemo(function()
		return {
			refCache = refCache,
			setMountedCursors = setMountedCursors,
			getCursor = function(p)
				local mappedCursor = KeyUtilities.mapCursorToKey(p, tokens)

				setMountedCursors(function(byMappedCursor)
					if byMappedCursor[mappedCursor] == nil then
						return Dash.union(byMappedCursor, { [mappedCursor] = true })
					end
					return byMappedCursor
				end)

				return refCache[mappedCursor]
			end,
		}
	end, { refCache, setMountedCursors, tokens })

	local function fn()
		local children = {}

		for text, _ in mountedCursors do
			local isVisible = refCache[text] ~= nil and state ~= nil and refCache[text].current == state

			local parts = string.split(text, " ")
			if #parts == 2 then
				local cursorType, colorNamespace = KeyUtilities.decodeCursorTypeKey(parts)

				children[text] = React.createElement(Cursor, {
					ref = refCache[text],
					isVisible = isVisible,
					cursorType = cursorType,
					colorNamespace = colorNamespace,
				})
			else
				local cornerRadius, offset, borderWidth, colorNamespace = KeyUtilities.decodeKey(parts)

				children[text] = React.createElement(CursorComponent, {
					ref = refCache[text],
					isVisible = isVisible,
					cornerRadius = cornerRadius,
					offset = offset,
					borderWidth = borderWidth,
					colorNamespace = colorNamespace,
				})
			end
		end

		return children
	end

	React.useEffect(function()
		if ref.current == nil or not game:IsAncestorOf(ref.current) then
			return
		end

		local isDescendant = isPluginSecurity() and ref.current:IsDescendantOf(coreGui)

		local function setUpSelectionImageObjectConnection()
			if isDescendant then
				return guiService:GetPropertyChangedSignal("SelectedCoreObject"):Connect(function()
					if guiService.SelectedCoreObject == nil then
						setState(nil)
					else
						setState(guiService.SelectedCoreObject.SelectionImageObject)
					end
				end)
			end
			return guiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
				if guiService.SelectedObject == nil then
					setState(nil)
				else
					setState(guiService.SelectedObject.SelectionImageObject)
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

	return React.createElement(CursorContext.Provider, { value = value }, {
		Children = React.createElement(React.Fragment, {}, props.children),

		FoundationCursorContainer = React.createElement("Frame", {
			Size = UDim2.new(0, 0, 0, 0),
			Visible = false,
			ref = ref,
		}, fn()),
	})
end

return CursorProvider