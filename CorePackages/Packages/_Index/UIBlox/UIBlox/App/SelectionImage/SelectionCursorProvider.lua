local Package = script.Parent.Parent.Parent.Parent

local Roact = require(Package.Roact)
local RoactGamepad = require(Package.RoactGamepad)
local Cryo = require(Package.Cryo)

local CursorKind = require(script.Parent.CursorKind)
local SelectionImageContext = require(script.Parent.SelectionImageContext)
local OnRootedListener = require(script.Parent.OnRootedListener)
local GuiService = game:GetService("GuiService")
local CoreGui = game:GetService("CoreGui")

local SelectionCursorProvider = Roact.PureComponent:extend("SelectionCursorProvider")

function SelectionCursorProvider:init()
	self.ref = Roact.createRef()
	self.refs = RoactGamepad.createRefCache()
	self.state = {
		mountedCursors = {},
		currentSelection = nil,
		currentCoreSelection = nil,
	}

	function self.getSelectionCursor(key)
		assert(
			CursorKind.isEnumValue(key),
			("Invalid arg #1: expected a CursorKind enum variant, got %s"):format(tostring(key))
		)

		warn("UIBlox's SelectionCursor is deprecated and should not be used anymore.")

		if self.state.mountedCursors[key] == nil then
			self:setState(function(p)
				return {
					mountedCursors = Cryo.Dictionary.join(p.mountedCursors, { [key] = true }),
				}
			end)
		end

		return self.refs[key]
	end

	function self.initSelectionChangedListener(instance)
		if instance == nil then
			return
		end

		if self.coreSelectionListener ~= nil then
			self.coreSelectionListener:Disconnect()
			self.coreSelectionListener = nil
		end
		if self.selectionListener ~= nil then
			self.selectionListener:Disconnect()
			self.selectionListener = nil
		end

		if instance:IsDescendantOf(CoreGui) then
			self.coreSelectionListener = GuiService:GetPropertyChangedSignal("SelectedCoreObject"):Connect(function()
				if
					self.state.currentCoreSelection == nil
					or GuiService.SelectedCoreObject == nil
					or self.state.currentCoreSelection.SelectionImageObject ~= GuiService.SelectedCoreObject.SelectionImageObject
				then
					self:setState({ currentCoreSelection = GuiService.SelectedCoreObject })
				end
			end)
		else
			self.selectionListener = GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
				if
					self.state.currentSelection == nil
					or GuiService.SelectedObject == nil
					or self.state.currentSelection.SelectionImageObject ~= GuiService.SelectedObject.SelectionImageObject
				then
					self:setState({ currentSelection = GuiService.SelectedObject })
				end
			end)
		end
	end
end

function SelectionCursorProvider:didMount()
	self.initSelectionChangedListener(self.ref:getValue())
end

function SelectionCursorProvider:willUnmount()
	if self.coreSelectionListener ~= nil then
		self.coreSelectionListener:Disconnect()
		self.coreSelectionListener = nil
	end
	if self.selectionListener ~= nil then
		self.selectionListener:Disconnect()
		self.selectionListener = nil
	end
end

function SelectionCursorProvider:render()
	local children = {}
	for k, _ in pairs(self.state.mountedCursors) do
		local rawValue = k.rawValue()
		local text = tostring(rawValue)
		local isVisible = false

		if
			self.refs[k] ~= nil
			and (
				self.state.currentSelection ~= nil
				and self.refs[k].current == self.state.currentSelection.SelectionImageObject
				or self.state.currentCoreSelection ~= nil
					and self.refs[k].current == self.state.currentCoreSelection.SelectionImageObject
			)
		then
			isVisible = true
		end

		children[text] = Roact.createElement(rawValue, {
			isVisible = isVisible,
			cursorRef = self.refs[k],
		})
	end

	return Roact.createElement(SelectionImageContext.Provider, { value = self.getSelectionCursor }, {
		CursorContainer = Roact.createElement("Frame", {
			Size = UDim2.new(0, 0, 0, 0),
			Visible = false,
		}, children),
		OnRootedListener = Roact.createElement(OnRootedListener, {
			onRooted = self.initSelectionChangedListener,
		}),
		Children = Roact.createFragment(self.props[Roact.Children]),
	})
end

return SelectionCursorProvider