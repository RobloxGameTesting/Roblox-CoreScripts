local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local SharedFlags = require(parent.SharedFlags)
local SignalsReact = require(parent.SignalsReact)

local FoundationProvider = Foundation.FoundationProvider
local Snackbar_DEPRECATED = Foundation.Snackbar_DEPRECATED
local Toast = Foundation.Toast
local View = Foundation.View

local ColorMode = Foundation.Enums.ColorMode

local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useScreenSize = MomentsCommon.Hooks.useScreenSize
local useStatusBarHeight = MomentsCommon.Hooks.useStatusBarHeight
local useTokens = Foundation.Hooks.useTokens

local SwipeableToastContainer = require(Moments.Components.SwipeableToast.SwipeableToastContainer)
local ThumbnailToast = require(Moments.Components.ThumbnailToast)
local GetToastStore = require(Moments.Stores.GetToastStore)
local createToastStore = require(Moments.Stores.GetToastStore.createToastStore)

local Constants = require(Moments.Constants)
local momentLayout = require(Moments.Components.Feed.Items.Moment.momentLayout)
local useScreenBottomInset = require(Moments.Hooks.useScreenBottomInset)
local FFlagMomentsEngagementToasts = require(Moments.Flags.FFlagMomentsEngagementToasts)
local FFlagMomentsEngagementToastSwipe = require(Moments.Flags.FFlagMomentsEngagementToastSwipe)
local FFlagMomentsToastOverlayAboveSheets = require(Moments.Flags.FFlagMomentsToastOverlayAboveSheets)
local FFlagMomentsComments = SharedFlags.FFlagMomentsComments
local FFlagMomentsPostFeedbackPostingSnackbar = SharedFlags.FFlagMomentsPostFeedbackPostingSnackbar

local getExperienceDetailsSheetStore = if FFlagMomentsToastOverlayAboveSheets
	then require(Moments.ExperienceDetailsSheet.Sheet.getExperienceDetailsSheetStore)
	else nil

local getCommentsSheetStore = if FFlagMomentsToastOverlayAboveSheets and FFlagMomentsComments
	then require(Moments.Components.Comments.Sheet.getCommentsSheetStore)
	else nil

local function ToastItem(props)
	local entry = props.entry
	local onDismiss = props.onDismiss

	React.useEffect(function()
		local thread = task.delay(entry.data.duration or 3, function()
			onDismiss(entry.id)
		end)
		return function()
			task.cancel(thread)
		end
	end, { entry.id, entry.data.duration, onDismiss })

	if entry.data.variant == "snackbar" then
		return React.createElement(Snackbar_DEPRECATED, {
			title = entry.data.title,
			LayoutOrder = entry.id,
		})
	end

	local thumbnail = entry.data.thumbnail
	if thumbnail ~= nil and thumbnail ~= "" then
		return React.createElement(ThumbnailToast, {
			title = entry.data.title,
			text = entry.data.text,
			thumbnail = thumbnail,
			actions = entry.data.actions,
			LayoutOrder = entry.id,
			width = props.toastWidth,
		})
	end

	local actions
	if entry.data.actions ~= nil then
		local list = {}
		for _, action in entry.data.actions do
			table.insert(list, { text = action.text, onActivated = action.onActivated })
		end
		actions = list
	end

	return React.createElement(Toast, {
		title = entry.data.title,
		text = if entry.data.text ~= "" then entry.data.text else nil,
		actions = actions,
		LayoutOrder = entry.id,
		width = props.toastWidth,
	})
end

local function BottomToastStack(props)
	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()

	local screenBottomInset = useScreenBottomInset()

	local infoBottomGap = momentLayout.getInfoBottomGap(tokens, screenBottomInset, deviceInsets.bottom)
	local offset = screenBottomInset + infoBottomGap + tokens.Padding.Large - tokens.Padding.Medium

	return React.createElement(View, {
		tag = "position-bottom-center anchor-bottom-center size-full-0 auto-y",
		ZIndex = Constants.ZIndex.Toasts,
		padding = {
			bottom = UDim.new(0, offset),
			left = UDim.new(0, deviceInsets.left + tokens.Padding.Large),
			right = UDim.new(0, deviceInsets.right + tokens.Padding.Large),
		},
	}, {
		DarkScope = React.createElement(FoundationProvider, { colorMode = ColorMode.Dark }, {
			Stack = React.createElement(
				View,
				{ tag = "col align-x-center gap-small size-full-0 auto-y" },
				props.children
			),
		}),
	})
end

local function BelowHeaderToastStack(props)
	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()
	local statusBarHeight = useStatusBarHeight()

	local sum = statusBarHeight + tokens.Size.Size_1400

	return React.createElement(View, {
		tag = "col gap-small position-top-center anchor-top-center auto-xy",
		ZIndex = Constants.ZIndex.Toasts,
		padding = {
			top = UDim.new(0, sum + tokens.Padding.Small),
			left = UDim.new(0, deviceInsets.left + tokens.Padding.Large),
			right = UDim.new(0, deviceInsets.right + tokens.Padding.Large),
		},
	}, props.children)
end

local function TopToastStack(props)
	local deviceInsets = MomentsCommon.Hooks.useDeviceInsets()
	local screenGui = Foundation.Hooks.useOverlay()
	local tokens = useTokens()
	local signalState = false
	if getExperienceDetailsSheetStore ~= nil then
		signalState = SignalsReact.useSignalState(getExperienceDetailsSheetStore(false).getIsOpen)
	end
	local signalState2 = false
	if FFlagMomentsComments and getCommentsSheetStore ~= nil then
		signalState2 = SignalsReact.useSignalState(getCommentsSheetStore(false).getIsOpen)
	end

	local ref = React.useRef(false)
	if signalState2 or signalState then
		ref.current = true
	end
	if props.isTopShell == false or screenGui == nil then
		ref.current = false
	end
	local v = props.isTopShell ~= false and ref.current and screenGui ~= nil

	local screenGui2
	if not v or screenGui == nil then
		screenGui2 = nil
	elseif screenGui:IsA("ScreenGui") then
		screenGui2 = screenGui
	else
		screenGui2 = screenGui:FindFirstAncestorWhichIsA("ScreenGui")
	end

	local flag = screenGui2 ~= nil and screenGui2.ScreenInsets ~= Enum.ScreenInsets.None

	local element = React.createElement(View, {
		tag = "col gap-small position-top-center anchor-top-center auto-xy",
		testId = "moments-top-toast-stack",
		ZIndex = if v then 999 else Constants.ZIndex.Toasts,
		padding = {
			top = UDim.new(0, (flag and 0 or deviceInsets.top) + tokens.Padding.Large),
			left = UDim.new(0, (flag and 0 or deviceInsets.left) + tokens.Padding.Large),
			right = UDim.new(0, (flag and 0 or deviceInsets.right) + tokens.Padding.Large),
		},
	}, props.children)

	if v and screenGui ~= nil then
		return ReactRoblox.createPortal(element, screenGui)
	end

	return element
end

local function PlacedToastStacks(props)
	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()

	local children = {}
	local children2 = {}
	local children3 = {}
	local flag = false
	local flag2 = false
	local flag3 = false
	for _, entry in props.toasts do
		local element = React.createElement(ToastItem, {
			entry = entry,
			onDismiss = props.onDismiss,
			toastWidth = props.toastWidth,
		})
		if entry.data.placement == "bottom" then
			flag2 = true
			children2["Toast_" .. tostring(entry.id)] = element
		elseif entry.data.placement == "belowHeader" then
			flag3 = true
			children3["Toast_" .. tostring(entry.id)] = element
		else
			flag = true
			children["Toast_" .. tostring(entry.id)] = element
		end
	end

	return React.createElement(React.Fragment, nil, {
		Top = if FFlagMomentsToastOverlayAboveSheets
			then (if flag then React.createElement(TopToastStack, {
				children = children,
				isTopShell = props.isTopShell,
			}) else nil)
			else React.createElement(View, {
				tag = "col gap-small position-top-center anchor-top-center auto-xy",
				ZIndex = Constants.ZIndex.Toasts,
				padding = {
					top = UDim.new(0, deviceInsets.top + tokens.Padding.Large),
					left = UDim.new(0, deviceInsets.left + tokens.Padding.Large),
					right = UDim.new(0, deviceInsets.right + tokens.Padding.Large),
				},
			}, children),
		Bottom = if flag2 then React.createElement(BottomToastStack, { children = children2 }) else nil,
		BelowHeader = if flag3 then React.createElement(BelowHeaderToastStack, { children = children3 }) else nil,
	})
end

local function noop() end

local function SwipeToastCard(props)
	local data = props.entry.data
	if data.variant == "snackbar" then
		return React.createElement(Snackbar_DEPRECATED, { title = data.title })
	end

	local actions
	if data.actions ~= nil then
		local list = {}
		for _, action in data.actions do
			table.insert(list, {
				text = action.text,
				onActivated = if props.isExiting then noop else action.onActivated,
			})
		end
		actions = list
	end

	local thumbnail = data.thumbnail
	if thumbnail ~= nil and thumbnail ~= "" then
		return React.createElement(ThumbnailToast, {
			title = data.title,
			text = data.text,
			thumbnail = thumbnail,
			actions = actions,
			width = props.toastWidth,
		})
	end

	local actions2
	if actions ~= nil then
		local list = {}
		for _, action in actions do
			table.insert(list, { text = action.text, onActivated = action.onActivated })
		end
		actions2 = list
	end

	return React.createElement(Toast, {
		title = data.title,
		text = if data.text ~= "" then data.text else nil,
		actions = actions2,
		width = props.toastWidth,
	})
end

local function SwipeToastLayer(props)
	local tokens = useTokens()
	local statusBarHeight = useStatusBarHeight()

	local restTop = statusBarHeight + tokens.Size.Size_1400 + tokens.Padding.Small
	local hostSize, setHostSize = React.useState(Vector2.zero)
	local ref = React.useRef({})
	local _, setState = React.useState(0)

	local idSet = {}
	for _, entry in props.entries do
		idSet[entry.id] = true
	end
	local idSet2 = {}
	for _, v in ref.current do
		idSet2[v.id] = true
	end
	for _, entry in props.entries do
		if not idSet2[entry.id] then
			table.insert(ref.current, entry)
		end
	end

	local callback = React.useCallback(function(id: number)
		local current = {}
		for _, v in ref.current do
			if v.id ~= id then
				table.insert(current, v)
			end
		end
		ref.current = current
		setState(function(x: number)
			return x + 1
		end)
	end, {})

	local callback2 = React.useCallback(function(guiObject)
		setHostSize(guiObject.AbsoluteSize)
	end, {})

	local children = {}
	if hostSize.X > 0 then
		for _, entry in ref.current do
			local id = entry.id
			local isExiting = not idSet[id]
			children["Toast_" .. tostring(id)] = React.createElement(SwipeableToastContainer, {
				card = React.createElement(SwipeToastCard, {
					entry = entry,
					toastWidth = props.toastWidth,
					isExiting = isExiting,
				}),
				width = props.toastWidth.Offset,
				hostSize = hostSize,
				restTop = restTop,
				duration = entry.data.duration or 3,
				isExiting = isExiting,
				onDismiss = function()
					props.onDismiss(id)
				end,
				onExited = function()
					callback(id)
				end,
			})
		end
	end

	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = Constants.ZIndex.Toasts,
		[React.Change.AbsoluteSize] = callback2,
	}, children)
end

local function SwipeToastOverlay(props)
	local toasts = {}
	local entries = {}
	for _, toast in props.toasts do
		table.insert(if toast.data.placement == "belowHeader" then entries else toasts, toast)
	end

	return React.createElement(React.Fragment, nil, {
		Stacks = if #toasts > 0
			then React.createElement(PlacedToastStacks, {
				toasts = toasts,
				onDismiss = props.onDismiss,
				toastWidth = props.toastWidth,
				isTopShell = if FFlagMomentsToastOverlayAboveSheets then props.isTopShell else nil,
			})
			else nil,

		SwipeLayer = React.createElement(SwipeToastLayer, {
			entries = entries,
			onDismiss = props.onDismiss,
			toastWidth = props.toastWidth,
		}),
	})
end

local function ToastOverlay(props)
	local toastStore = GetToastStore(false)
	local toasts = SignalsReact.useSignalState(toastStore.getToasts)
	local deviceInsets = useDeviceInsets()
	local screenSize = useScreenSize()
	local tokens = useTokens()

	local onDismiss = React.useCallback(function(p: number)
		toastStore.dismissToast(p)
	end, { toastStore.dismissToast })

	if FFlagMomentsEngagementToasts and FFlagMomentsEngagementToastSwipe then
		return React.createElement(SwipeToastOverlay, {
			toasts = toasts,
			onDismiss = onDismiss,
			toastWidth = UDim.new(0, math.min(400, screenSize.X - 40)),
			isTopShell = if FFlagMomentsToastOverlayAboveSheets and props ~= nil then props.isTopShell else nil,
		})
	end

	if #toasts == 0 then
		return nil
	end

	local udim = UDim.new(0, math.min(400, screenSize.X - 40))

	if FFlagMomentsPostFeedbackPostingSnackbar or FFlagMomentsEngagementToasts then
		return React.createElement(PlacedToastStacks, {
			toasts = toasts,
			onDismiss = onDismiss,
			toastWidth = udim,
			isTopShell = if FFlagMomentsToastOverlayAboveSheets and props ~= nil then props.isTopShell else nil,
		})
	end

	local children = {}
	for _, entry in toasts do
		children["Toast_" .. tostring(entry.id)] = React.createElement(ToastItem, {
			entry = entry,
			onDismiss = onDismiss,
			toastWidth = udim,
		})
	end

	if FFlagMomentsToastOverlayAboveSheets then
		return React.createElement(TopToastStack, {
			children = children,
			isTopShell = if props ~= nil then props.isTopShell else nil,
		})
	end
	return React.createElement(View, {
		tag = "col gap-small position-top-center anchor-top-center auto-xy",
		ZIndex = Constants.ZIndex.Toasts,
		padding = {
			top = UDim.new(0, deviceInsets.top + tokens.Padding.Large),
			left = UDim.new(0, deviceInsets.left + tokens.Padding.Large),
			right = UDim.new(0, deviceInsets.right + tokens.Padding.Large),
		},
	}, children)
end

return ToastOverlay