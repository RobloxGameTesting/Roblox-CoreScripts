local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Motion = require(parent.Motion)

local Button = Foundation.Button
local IconButton = Foundation.IconButton
local SegmentedControl = Foundation.SegmentedControl
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize
local SearchBarContainer = require(BuildExperience.Components.SearchBar.SearchBarContainer)
local LibraryWorldBackdropView = require(script.Parent.LibraryWorldCutout.LibraryWorldBackdropView)
local useLibraryWorldCutoutViewModel = require(script.Parent.LibraryWorldCutout.useLibraryWorldCutoutViewModel)
local releaseFocusWithin = require(BuildExperience.utils.releaseFocusWithin)
local useTypedQueryBinding = require(script.Parent.useTypedQueryBinding)
local useHardwareInsets = require(BuildExperience.Components.ChatSheet.useHardwareInsets)
local FFlagBuildExperienceLibrary = require(parent.SharedFlags).FFlagBuildExperienceLibrary
local FFlagBuildExperienceLibraryHeaderTopPadding = require(BuildExperience.Flags.FFlagBuildExperienceLibraryHeaderTopPadding)
local FFlagBuildExperienceLibraryPolish1204 = require(BuildExperience.Flags.FFlagBuildExperienceLibraryPolish1204)

local v = {
	Top = {
		UDim2.fromOffset(-10000, -10000),
		UDim2.new(1, 20000, 0, 10000),
	},
	Bottom = {
		UDim2.new(0, -10000, 1, 0),
		UDim2.new(1, 20000, 0, 10000),
	},
	Left = { UDim2.fromOffset(-10000, 0), UDim2.new(0, 10000, 1, 0) },
	Right = { UDim2.fromScale(1, 0), UDim2.new(0, 10000, 1, 0) },
}

local function LibraryExperienceView(props)
	local tokens = Foundation.Hooks.useTokens()
	local reducedMotion = Foundation.Hooks.usePreferences().reducedMotion
	local bottom = useHardwareInsets().bottom
	local state, setState = React.useState(props.isOpen)
	local motion, fn = Motion.useMotion({ transparency = if props.isOpen then 0 else 1 })
	React.useEffect(function()
		local flag = false
		if props.isOpen then
			setState(true)
		end
		fn(
			Motion.createState({ transparency = if props.isOpen then 0 else 1 }, {
				default = Motion.transition({
					duration = if reducedMotion or not props.showModeControl then 0 else 0.15,
					easingStyle = Enum.EasingStyle.Quad,
				}),
			}),
			{
				onAnimationComplete = function(flag2)
					if flag2 and not flag and not props.isOpen then
						setState(false)
					end
				end,
			}
		)
		return function()
			flag = true
		end
	end, { props.isOpen, props.showModeControl, reducedMotion, fn })
	local ref = React.useRef(nil)
	React.useEffect(function()
		local current = ref.current
		if current == nil or props.isWorldAvailable ~= false then
			return nil
		end
		local selectables = { [current] = current.Selectable }
		local textTransparencies = {}
		for _, guiObject in current:GetDescendants() do
			if guiObject:IsA("GuiButton") then
				selectables[guiObject] = guiObject.Selectable
			elseif guiObject:IsA("TextLabel") then
				textTransparencies[guiObject] = guiObject.TextTransparency
			end
		end
		for k in selectables do
			k.Selectable = false
		end
		for guiObject, textTransparency in textTransparencies do
			guiObject.TextTransparency = 1 - (1 - textTransparency) * 0.5
		end
		return function()
			for k, selectable in selectables do
				k.Selectable = selectable
			end
			for guiObject, textTransparency in textTransparencies do
				guiObject.TextTransparency = textTransparency
			end
		end
	end, { props.isWorldAvailable, props.showModeControl })
	local worldCutout = props.worldCutout
	local isTransitioning = worldCutout ~= nil and worldCutout.isTransitioning
	local groupTransparency
	if worldCutout ~= nil and isTransitioning then
		groupTransparency = worldCutout.progress
	else
		groupTransparency = motion.transparency
	end
	local isOpen = props.isOpen or state or isTransitioning
	local backgroundStyle = groupTransparency:map(function(transparency: number)
		return { Color3 = tokens.Color.Surface.Surface_0.Color3, Transparency = transparency }
	end)
	local state2, setState2 = React.useState(nil)
	local hasQuery = props.isOpen and props.onQueryChanged ~= nil and props.query ~= nil
	local onBack = props.onBack
	local title = props.title or props.assetLabel
	local shouldFocus = state2 == title
	local v2 = hasQuery and (shouldFocus or props.query ~= "")

	React.useEffect(function()
		setState2(nil)
	end, { props.title, props.isOpen })
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)

	local function fn2(p): boolean
		local current = ref3.current
		if p == nil or current == nil then
			return false
		end
		local vector = Vector2.new(p.Position.X, p.Position.Y) - current.AbsolutePosition
		return vector.X >= 0
			and vector.Y >= 0
			and vector.X <= current.AbsoluteSize.X
			and vector.Y <= current.AbsoluteSize.Y
	end
	local function fn3() -- 4 equivalent calls inferred from this helper
		releaseFocusWithin(ref2.current)
	end
	local query, fn4 = useTypedQueryBinding(props.query)
	local function fn5() -- 2 equivalent calls inferred from this helper
		fn4("")
		if props.onSearchReset ~= nil then
			props.onSearchReset()
		else
			props.onQueryChanged("")
		end
	end
	local children = {}
	for k, v3 in v do
		children[k] = React.createElement(View, {
			Position = v3[1],
			Size = v3[2],
			backgroundStyle = backgroundStyle,
			testId = `Library.Experience.SafeAreaFill.{k}`,
		})
	end

	return React.createElement(View, {
		Size = UDim2.new(1, 0, 1, bottom),
		tag = "col",
		backgroundStyle = { Transparency = 1 },
		testId = "Library.Experience",
	}, {
		SafeAreaFill = React.createElement("Folder", nil, children),
		Header = React.createElement(View, {
			LayoutOrder = 1,
			backgroundStyle = backgroundStyle,
			onActivated = function() end,
			selection = { Selectable = false },
			stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
			tag = {
				["row align-y-center gap-small size-full-0 auto-y padding-x-medium"] = true,
				["padding-top-medium"] = FFlagBuildExperienceLibraryHeaderTopPadding,
				["padding-top-xxlarge"] = not FFlagBuildExperienceLibraryHeaderTopPadding,
				["padding-bottom-small"] = props.showModeControl == true,
				["padding-bottom-medium"] = props.showModeControl ~= true,
			},
			ref = ref2,
			testId = "Library.Experience.Header",
		}, {
			Leading = React.createElement(View, {
				LayoutOrder = 1,
				backgroundStyle = if props.isOpen then nil else tokens.Color.OverMedia.OverMedia_0,
				tag = "auto-xy radius-circle",
				testId = "Library.Experience.LeadingChip",
			}, {
				Button = React.createElement(IconButton, {
					icon =
						if onBack ~= nil or FFlagBuildExperienceLibrary then IconName.ChevronLargeLeft else IconName.X,
					isCircular = true,
					ref = ref3,
					onActivated = function()
						local fn = onBack or props.onLeave
						fn3() -- inferred equivalent call
						setState2(nil)
						if v2 and onBack == nil then
							fn5() -- inferred equivalent call
						else
							fn()
						end
					end,
					size = InputSize.Large,
					variant = ButtonVariant.Utility,
					testId = onBack ~= nil and "Library.Experience.Back" or "Library.Experience.Leave",
				}),
			}),
			Title = if not v2
				then React.createElement(Text, {
					LayoutOrder = 2,
					Text = title,
					tag = "fill text-heading-small text-align-x-left text-truncate-end content-emphasis",
					testId = "Library.Experience.Title",
				})
				else React.createElement(
					View,
					{ LayoutOrder = 2, tag = "grow auto-y", testId = "Library.Experience.Search" },
					{
						Input = React.createElement(SearchBarContainer, {
							key = title,
							query = query,
							placeholder = props.searchPlaceholder,
							setQuery = function(query: string)
								fn4(query)
								props.onQueryChanged(query)
							end,
							clear = function()
								fn3() -- inferred equivalent call
								fn5() -- inferred equivalent call
							end,
							onDismiss = function()
								fn3() -- inferred equivalent call
								setState2(nil)
							end,
							onFocusLost = function(p)
								if query:getValue() == "" and not fn2(p) then
									setState2(nil)
								end
							end,
							shouldFocus = shouldFocus,
						}),
					}
				),
			Search = if hasQuery and not v2
				then React.createElement(IconButton, {
					LayoutOrder = if FFlagBuildExperienceLibraryPolish1204 then 4 else 3,
					icon = IconName.MagnifyingGlass,
					onActivated = function()
						setState2(title)
					end,
					size = InputSize.Large,
					variant = ButtonVariant.Utility,
					testId = "Library.Experience.Search.Action",
				})
				else nil,

			SelectAll = if props.isOpen and props.onSelectAll ~= nil and props.selectAllLabel ~= nil
				then React.createElement(Button, {
					LayoutOrder = if FFlagBuildExperienceLibraryPolish1204 then 3 else 4,
					text = props.selectAllLabel,
					onActivated = function()
						fn3() -- inferred equivalent call
						props.onSelectAll()
					end,

					size = if FFlagBuildExperienceLibraryPolish1204 then InputSize.Large else InputSize.Medium,
					variant = ButtonVariant.Utility,
					testId = "Library.Experience.SelectAll",
				})
				else nil,
		}),

		ModeRow = if props.showModeControl
			then React.createElement(View, {
				LayoutOrder = 2,
				backgroundStyle = backgroundStyle,
				tag = "row align-x-center size-full-0 auto-y padding-x-medium padding-bottom-medium",
				testId = "Library.Experience.ModeRow",
			}, {
				Control = React.createElement(SegmentedControl, {
					isCircular = true,
					segments = {
						{ id = "Library", text = props.assetLabel },
						{ id = "World", text = props.worldLabel, ref = ref },
					},
					value = props.isOpen and "Library" or "World",
					onActivated = function(kind: string)
						if kind == "Library" then
							props.onShowLibrary()
						elseif kind == "World" then
							props.onShowWorld()
						end
					end,

					size = if FFlagBuildExperienceLibraryPolish1204 then InputSize.Large else InputSize.Medium,
					testId = "Library.Experience.Mode",
				}),
			})
			else nil,

		Content = React.createElement(View, {
			LayoutOrder = 3,
			ref = if worldCutout ~= nil then worldCutout.onContentRectChanged else nil,
			onAbsolutePositionChanged = if worldCutout ~= nil then worldCutout.onContentRectChanged else nil,
			onAbsoluteSizeChanged = if worldCutout ~= nil then worldCutout.onContentRectChanged else nil,
			tag = "fill size-full-0 clip",
			testId = "Library.Experience.Content",
		}, {
			Backdrop = if worldCutout ~= nil
				then React.createElement(LibraryWorldBackdropView, {
					hole = if worldCutout.showHole then worldCutout.hole else nil,
					progress = worldCutout.progress,
					cornerRadius = tokens.Radius.Medium,
					color = tokens.Color.Surface.Surface_0.Color3,
					transparency = if isTransitioning
						then worldCutout.progress:map(function()
							return 0
						end)
						else motion.transparency,
					Visible = isOpen,
					ZIndex = 1,
				})
				else nil,

			Body = React.createElement(View, {
				Visible = isOpen,
				GroupTransparency = groupTransparency,
				ZIndex = 2,
				backgroundStyle = if worldCutout ~= nil then { Transparency = 1 } else nil,
				tag = { ["size-full clip"] = true, ["bg-surface-0"] = worldCutout == nil },
				testId = "Library.Experience.Body",
			}, props.children),
			WorldViewport = if not props.isOpen and not isTransitioning and props.onWorldViewportChanged ~= nil
				then React.createElement(View, {
					ZIndex = 3,
					tag = "size-full",
					ref = props.onWorldViewportChanged,
					onAbsolutePositionChanged = props.onWorldViewportChanged,
					onAbsoluteSizeChanged = props.onWorldViewportChanged,
					backgroundStyle = { Transparency = 1 },
					testId = "Library.Experience.WorldViewport",
				})
				else nil,
		}),
	})
end

return LibraryExperienceView