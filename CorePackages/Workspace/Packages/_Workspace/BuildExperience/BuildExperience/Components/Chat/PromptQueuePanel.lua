local UserInputService = game:GetService("UserInputService")

local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local useClosableFocusRoot = require(BuildExperience.utils.useClosableFocusRoot)
local PromptQueueUiTypes = require(BuildExperience.PromptQueue.PromptQueueUiTypes)
local promptQueueDrag = require(script.Parent.promptQueueDrag)

local Menu = Foundation.Menu
local useMeasurableRef = Foundation.Hooks.useMeasurableRef
local View = Foundation.View

local function noop() end

local function oneLine(text: string) -- 1 equivalent call inferred from this helper
	return (string.gsub(text, "%s*\n%s*", " "))
end

local function rowLabel(item) -- 2 equivalent calls inferred from this helper
	local text = oneLine(item.text) -- inferred equivalent call
	local attachmentCount = item.attachmentCount or 0
	if string.match(text, "^%s*$") ~= nil and attachmentCount > 0 then
		return attachmentCount == 1 and "1 attachment" or `{attachmentCount} attachments`
	end
	return text
end

local function defaultMaxVisibleRows(): number -- 1 equivalent call inferred from this helper
	return if UserInputService.MouseEnabled and not UserInputService.TouchEnabled then 8 else 5
end

local function isPointerStart(input): boolean -- 1 equivalent call inferred from this helper
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function itemRow(props)
	local enums = Foundation.Enums
	local item = props.item
	local testId = `PromptQueuePanel.Item.{item.id}`
	local attachmentCount = item.attachmentCount or 0
	local flag = string.match(item.text, "^%s*$") == nil
	local text = rowLabel(item) -- inferred equivalent call
	local attachments
	if flag and attachmentCount > 0 then
		attachments = React.createElement(View, {
			LayoutOrder = 2,
			tag = "row align-y-center gap-xxsmall auto-xy",
			testId = `{testId}.Attachments`,
		}, {
			Icon = React.createElement(Foundation.Icon, {
				LayoutOrder = 1,
				name = enums.IconName.Image,
				size = enums.IconSize.XSmall,
			}),
			Count = React.createElement(Foundation.Text, {
				LayoutOrder = 2,
				Text = tostring(attachmentCount),
				tag = "auto-xy text-caption-medium content-muted",
				testId = `{testId}.AttachmentCount`,
			}),
		})
	end

	local leading
	if not flag and attachmentCount > 0 then
		leading = React.createElement(Foundation.Icon, {
			LayoutOrder = 0,
			name = enums.IconName.Image,
			size = enums.IconSize.XSmall,
		})
	end

	local line = React.createElement(View, {
		LayoutOrder = 1,
		ref = props.anchorRef,
		Size = UDim2.new(1, 0, 0, 32),
		tag = "row align-y-center gap-xsmall padding-x-medium",

		testId = `{testId}.Line`,
	}, {
		Body = React.createElement(View, {
			LayoutOrder = 1,
			Size = UDim2.new(0, 0, 0, 32),
			tag = "grow row align-y-center",
			testId = `{testId}.Body`,
		}, {
			Leading = leading,
			Text = if props.isLoading
				then React.createElement(Foundation.Skeleton, {
					LayoutOrder = 1,
					Size = UDim2.new(0.6, 0, 0, 12),
					radius = enums.Radius.Small,
					testId = `{testId}.Loading`,
				})
				else React.createElement(Foundation.Text, {
					LayoutOrder = 1,
					Text = text,
					tag = "fill auto-y text-body-small text-truncate-end text-align-x-left "
						.. (props.isBusy and "content-muted" or "content-default"),
					testId = `{testId}.Text`,
				}),
		}),
		Attachments = attachments,
		Actions = if props.isHovered and not props.isDragged and not props.isBusy
			then React.createElement(View, {
				LayoutOrder = 3,
				ZIndex = 3,
				ref = props.actionsRef,
				tag = "row align-y-center gap-xsmall auto-xy",
				testId = `{testId}.Actions`,
			}, {
				Edit = if props.onEdit ~= nil
					then React.createElement(Foundation.IconButton, {
						LayoutOrder = 1,
						icon = enums.IconName.Pencil,
						size = enums.InputSize.XSmall,
						variant = enums.ButtonVariant.Utility,
						isCircular = true,
						isDisabled = props.isEditDisabled,
						onActivated = props.onEdit,
						testId = `{testId}.Edit`,
					})
					else nil,

				SendNow = if props.onSteer ~= nil
					then React.createElement(Foundation.IconButton, {
						LayoutOrder = 2,
						icon = enums.IconName.CircleArrowUp,
						size = enums.InputSize.XSmall,
						variant = enums.ButtonVariant.Utility,
						isCircular = true,
						onActivated = props.onSteer,
						testId = `{testId}.SendNow`,
					})
					else nil,

				Remove = if props.onRemove ~= nil
					then React.createElement(Foundation.IconButton, {
						LayoutOrder = 3,
						icon = enums.IconName.XSmall,
						size = enums.InputSize.XSmall,
						variant = enums.ButtonVariant.Utility,
						isCircular = true,
						onActivated = props.onRemove,
						testId = `{testId}.Remove`,
					})
					else nil,
			})
			else nil,
	})

	local surface = React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
		[React.Event.InputBegan] = function(_, input)
			if input.UserInputType == Enum.UserInputType.MouseMovement then
				props.onHoverChanged(true)
			else
				local current = props.actionsRef.current
				local flag = current ~= nil
					and input.Position.X >= current.AbsolutePosition.X
					and input.Position.X <= current.AbsolutePosition.X + current.AbsoluteSize.X
				if not flag then
					props.onInputBegan(input)
				end
			end
		end,
		[React.Event.InputEnded] = function(_, input)
			if input.UserInputType == Enum.UserInputType.MouseMovement then
				props.onHoverChanged(false)
			end
		end,
	})

	local menu = React.createElement(Menu, {
		LayoutOrder = 2,
		ref = props.menuFocusRootRef,
		testId = `--build-experience-menu-prompt-queue-item-{props.item.id}`,
		anchorRef = props.menuAnchorRef,
		align = if props.isMenuAlignEnd then enums.PopoverAlign.End else enums.PopoverAlign.Start,
		isOpen = props.isMenuOpen,
		items = props.menuItems,
		onActivated = props.onMenuActivated,
		onPressedOutside = props.onMenuClosed,
		side = enums.PopoverSide.Bottom,
		size = enums.InputSize.Medium,
	})

	if props.dragTop ~= nil then
		return React.createElement(View, {
			Position = UDim2.fromOffset(0, props.dragTop),
			Size = UDim2.new(1, 0, 0, 32),
			ZIndex = if props.isDragged then 10 else 1,
			tag = props.isDragged and "radius-medium bg-shift-300" or nil,
			testId = testId,
		}, { Line = line, Surface = surface, Menu = menu })
	end

	local tag
	if props.isHeld then
		tag = "radius-medium bg-shift-300"
	elseif props.isPressed or props.isMenuOpen then
		tag = "radius-medium bg-shift-200"
	elseif props.isHovered then
		tag = "radius-medium bg-shift-100"
	end
	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		Size = UDim2.new(1, 0, 0, 32),
		tag = tag,
		testId = testId,
	}, { Line = line, Surface = surface, Menu = menu })
end

local function menuItemsOf(flag: boolean, flag2: boolean, isDisabled: boolean, flag3: boolean)
	local list = {}
	if flag then
		table.insert(list, { id = "send-now", icon = Foundation.Enums.IconName.CircleArrowUp, text = "Send now" })
	end

	if flag2 then
		table.insert(list, {
			id = "edit",
			icon = Foundation.Enums.IconName.Pencil,
			text = "Edit",
			isDisabled = isDisabled,
		})
	end
	if flag3 then
		table.insert(list, { id = "remove", icon = Foundation.Enums.IconName.XSmall, text = "Remove" })
	end
	return list
end

local function isHeaderLoadingOf(busy, isOpen: boolean, item): boolean -- 1 equivalent call inferred from this helper
	return busy ~= nil and not isOpen and item ~= nil and busy.itemId == item.id
end

local function headerTextOf(isOpen: boolean, isPaused: boolean, item) -- 1 equivalent call inferred from this helper
	if isOpen then
		return isPaused and "Tasks (Paused)" or "Tasks"
	end
	if item ~= nil then
		return rowLabel(item) -- inferred equivalent call
	end
	return ""
end

local function headerLabelNode(props)
	if props.notice ~= nil then
		return React.createElement(Foundation.Text, {
			LayoutOrder = 1,
			Text = props.notice,
			tag = "fill auto-y text-truncate-end text-align-x-left text-body-small content-muted",
			testId = "PromptQueuePanel.Notice",
		})
	end
	if props.isLoading then
		return React.createElement(Foundation.Skeleton, {
			LayoutOrder = 1,
			Size = UDim2.new(0.6, 0, 0, 12),
			radius = Foundation.Enums.Radius.Small,
			testId = "PromptQueuePanel.Header.Loading",
		})
	end
	return React.createElement(Foundation.Text, {
		LayoutOrder = 1,
		Text = props.text,
		tag = "fill auto-y text-truncate-end text-align-x-left "
			.. (props.isOpen and "text-title-small content-emphasis" or "text-body-small content-default"),
		testId = "PromptQueuePanel.Header",
	})
end

local function trailingNode(props)
	local enums = Foundation.Enums
	if not props.isPaused then
		if props.isDispatching then
			return React.createElement(Foundation.Skeleton, {
				LayoutOrder = 2,
				Size = UDim2.fromOffset(40, 12),
				radius = enums.Radius.Small,
				testId = "PromptQueuePanel.Count.Loading",
			})
		end
		return React.createElement(Foundation.Text, {
			LayoutOrder = 2,
			Text = props.countLabel,
			tag = "auto-xy text-caption-medium content-muted",
			testId = "PromptQueuePanel.Count",
		})
	end
	if props.onResume == nil then
		return React.createElement(Foundation.Text, {
			LayoutOrder = 2,
			Text = "Paused",
			tag = "auto-xy text-caption-medium content-muted",
			testId = "PromptQueuePanel.PausedLabel",
		})
	end
	return React.createElement(View, {
		LayoutOrder = 2,

		onActivated = if props.isBusy then nil else props.onResume,
		tag = "auto-xy row align-y-center",
		testId = "PromptQueuePanel.Resume",
	}, {
		Label = if props.busy ~= nil and props.busy.kind == "resume"
			then React.createElement(Foundation.Skeleton, {
				Size = UDim2.fromOffset(48, 12),
				radius = enums.Radius.Small,
				testId = "PromptQueuePanel.Resume.Loading",
			})
			else React.createElement(Foundation.Text, {
				Text = "Resume",
				tag = "auto-xy text-title-small " .. (props.isBusy and "content-muted" or "content-emphasis"),
				testId = "PromptQueuePanel.Resume.Label",
			}),
	})
end

local function PromptQueuePanel(props)
	local promptQueue = props.promptQueue
	local tokens = Foundation.Hooks.useTokens()
	local maxVisibleRows = props.maxVisibleRows or defaultMaxVisibleRows() -- inferred equivalent call

	local xxSmall = tokens.Gap.XXSmall
	local sum = 32 * maxVisibleRows + xxSmall * (maxVisibleRows - 1)
	local onMove = promptQueue.onMove

	local isOpen, setIsOpen = React.useState(false)

	local state, setState = React.useState(nil)

	local state2, setState2 = React.useState(false)
	local state3, setState3 = React.useState(nil)
	local state4, setState4 = React.useState(nil)

	local ref = React.useRef(false)
	local ref2 = React.useRef(0)
	local function setMenuItemId(itemId: string?) -- 5 equivalent calls inferred from this helper
		if itemId == nil and ref.current then
			ref2.current = os.clock()
		end
		ref.current = itemId ~= nil
		setState4(itemId)
	end
	local state5, setState5 = React.useState(nil)

	local menuAnchorRef = useMeasurableRef(Vector2.zero, Vector2.zero)
	local isMenuAlignEnd, setIsMenuAlignEnd = React.useState(false)
	local onClose = React.useCallback(function()
		setMenuItemId(nil) -- inferred equivalent call
	end, {})
	local closableFocusRoot = useClosableFocusRoot({
		surfaceIdentifier = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum.ContextualMenu,
		isOpen = state4 ~= nil,
		onClose = onClose,
	})

	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(nil)
	local ref5 = React.useRef(false)
	local ref6 = React.useRef(nil)
	local ref7 = React.useRef(0)
	local ref8 = React.useRef(nil)

	local ref9 = React.useRef({})
	local ref10 = React.useRef({})

	local list = {}
	local current = {}
	local foundKey = 0
	for k, item in promptQueue.items do
		table.insert(list, item)
		table.insert(current, item.id)
		if item.isPinned == true then
			foundKey = k
		end
	end
	local text = table.concat(current, ",")
	local ref11 = React.useRef(current)
	ref11.current = current
	local ref12 = React.useRef(onMove)
	ref12.current = onMove

	local ref13 = React.useRef(false)

	local ref14 = React.useRef(false)
	ref14.current = promptQueue.busy ~= nil
	ref13.current = promptQueue.onSteer ~= nil or promptQueue.onEdit ~= nil or promptQueue.onRemove ~= nil

	local function endPress() -- 4 equivalent calls inferred from this helper
		ref7.current += 1
		ref6.current = nil
		ref3.current = nil
		ref4.current = nil
		ref5.current = false
		setState(nil)
		setState2(false)
		setState5(nil)

		setState3(nil)
	end

	React.useEffect(function()
		local current = ref3.current
		if current ~= nil and not promptQueueDrag.matchesList(current, ref11.current) then
			endPress() -- inferred equivalent call
		end
		local refCurrent = ref6.current
		if refCurrent ~= nil and not table.find(ref11.current, refCurrent.itemId) then
			endPress() -- inferred equivalent call
		end

		if state4 ~= nil and not table.find(ref11.current, state4) then
			setMenuItemId(nil) -- inferred equivalent call
		end
	end, { text, state4 })

	local function beginDrag(itemId: string, current)
		if ref12.current == nil or ref3.current ~= nil then
			return
		end
		local list = {}
		for i = 1, #ref11.current do
			list[i] = 32
		end

		local current2 = promptQueueDrag.startDrag(
			ref11.current,
			list,
			xxSmall,
			itemId,
			current.Position.Y,
			foundKey + 1
		)
		if current2 == nil then
			return
		end
		ref3.current = current2
		ref4.current = current
		ref5.current = false
	end

	local function onRowInputBegan(itemId: string, input)
		if not isPointerStart(input) or ref6.current ~= nil or ref3.current ~= nil or ref14.current then -- inferred equivalent call
			return
		end

		if ref.current or os.clock() - ref2.current < 0.15 then
			return
		end
		ref7.current += 1
		local current = ref7.current
		local current2 = { itemId = itemId, input = input, startY = input.Position.Y, isArmed = false }
		ref6.current = current2
		setState5(itemId)
		local function arm() -- 1 equivalent call inferred from this helper
			if current ~= ref7.current or ref6.current ~= current2 or current2.isArmed then
				return
			end
			beginDrag(itemId, current2.input)

			if ref3.current == nil then
				return
			end
			current2.isArmed = true

			if input.UserInputType == Enum.UserInputType.Touch then
				setState2(true)
			end
		end

		if input.UserInputType == Enum.UserInputType.Touch then
			task.delay(0.4, arm)
		else
			arm() -- inferred equivalent call
		end
	end

	React.useEffect(function()
		local connections = {}
		table.insert(
			connections,
			UserInputService.InputChanged:Connect(function(input)
				local current = ref6.current
				if current == nil then
					return
				end

				local isMouseMovement = current.input.UserInputType == Enum.UserInputType.MouseButton1
					and input.UserInputType == Enum.UserInputType.MouseMovement
				if input ~= current.input and not isMouseMovement then
					return
				end
				local y = input.Position.Y
				if not current.isArmed then
					if math.abs(y - current.startY) >= 6 then
						endPress() -- inferred equivalent call
					end
					return
				end
				local refCurrent = ref3.current
				if refCurrent == nil then
					return
				end
				if not ref5.current then
					if math.abs(y - refCurrent.startPointerY) < 6 then
						return
					end
					ref5.current = true
				end
				local current2 = promptQueueDrag.moveDrag(refCurrent, y)
				ref3.current = current2
				setState(current2)
			end)
		)

		table.insert(
			connections,
			UserInputService.InputEnded:Connect(function(input)
				local current = ref6.current
				if current == nil then
					return
				end
				local isMouseButton1 = current.input.UserInputType == Enum.UserInputType.MouseButton1
					and input.UserInputType == Enum.UserInputType.MouseButton1
				if input ~= current.input and not isMouseButton1 then
					return
				end
				local refCurrent = ref5.current
				local current2 = ref8.current
				local isCancel = input.UserInputState == Enum.UserInputState.Cancel
					or current2 ~= nil and promptQueueDrag.isOutsideList(
						input.Position.X,
						current2.AbsolutePosition.X,
						current2.AbsoluteSize.X,
						96
					)

				local current3 = ref3.current

				local current4 = ref12.current
				if refCurrent and not isCancel and current4 ~= nil and current3 ~= nil then
					local v, v2 = promptQueueDrag.finishDrag(current3, ref11.current)
					if v ~= nil and v2 ~= nil then
						current4(v, v2)
					end
				end
				local isTouch = current.input.UserInputType == Enum.UserInputType.Touch
				local itemId = if not refCurrent and not isCancel then current.itemId else nil
				endPress() -- inferred equivalent call

				if itemId ~= nil and isTouch and ref13.current then
					local entry = ref9.current[itemId]
					local current5 = if entry ~= nil then entry.current else nil
					if current5 ~= nil then
						local x = current5.AbsolutePosition.X
						local x2 = current5.AbsoluteSize.X
						local x3 = math.clamp(input.Position.X, x, x + x2)
						menuAnchorRef.current:SetPosition(
							Vector2.new(x3, current5.AbsolutePosition.Y + current5.AbsoluteSize.Y)
						)
						setIsMenuAlignEnd(x3 > x + x2 / 2)
					end
					setMenuItemId(itemId) -- inferred equivalent call
				end
			end)
		)

		table.insert(connections, UserInputService.WindowFocusReleased:Connect(endPress))
		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
			ref7.current += 1
			ref6.current = nil
			ref3.current = nil
			ref4.current = nil
		end
	end, {})

	local len = #promptQueue.items
	local isDispatching = promptQueue.isDispatching == true
	if len == 0 and not isDispatching then
		return nil
	end
	local busy = promptQueue.busy
	local isBusy = busy ~= nil

	local state6 = if state ~= nil and promptQueueDrag.matchesList(state, current) then state else nil
	local dragLayout
	if state6 ~= nil then
		dragLayout = promptQueueDrag.computeDragLayout(
			state6.heights,
			state6.gap,
			state6.draggedIndex,
			state6.targetIndex,
			state6.draggedTop
		)
	end

	local onEdit = promptQueue.onEdit
	local onSteer = promptQueue.onSteer
	local isPaused = promptQueue.paused ~= nil
	local children = {}
	for layoutOrder, item in list do
		local id = item.id

		local flag = onSteer ~= nil and item.isPinned ~= true and item.isPending ~= true
		local onRemove = promptQueue.onRemove
		local menuItems = menuItemsOf(flag, onEdit ~= nil, promptQueue.isEditDisabled == true, onRemove ~= nil)

		local function remove() -- 1 equivalent call inferred from this helper
			if onRemove ~= nil then
				onRemove(id)
			end
		end
		local anchorRef = ref9.current[id]
		if anchorRef == nil then
			anchorRef = { current = nil }
			ref9.current[id] = anchorRef
		end
		local actionsRef = ref10.current[id]
		if actionsRef == nil then
			actionsRef = { current = nil }
			ref10.current[id] = actionsRef
		end
		children[`Item-{id}`] = itemRow({
			anchorRef = anchorRef,
			actionsRef = actionsRef,
			layoutOrder = layoutOrder,
			item = item,
			isEditDisabled = promptQueue.isEditDisabled == true,
			isBusy = isBusy,
			isLoading = busy ~= nil and busy.itemId == id,
			dragTop = if dragLayout ~= nil then dragLayout[layoutOrder] else nil,
			isDragged = state6 ~= nil and state6.draggedIndex == layoutOrder,
			isHovered = state3 == id and not state2 and state6 == nil and not isBusy,
			isPressed = state5 == id,
			isHeld = state2 and state5 == id,
			menuAnchorRef = menuAnchorRef,
			isMenuAlignEnd = isMenuAlignEnd,
			isMenuOpen = state4 == id,
			menuFocusRootRef = if state4 == id then closableFocusRoot else nil,
			menuItems = menuItems,
			onMenuActivated = function(kind: string)
				setMenuItemId(nil) -- inferred equivalent call
				if kind == "send-now" and onSteer ~= nil then
					onSteer(id)
				elseif kind == "edit" and onEdit ~= nil then
					onEdit(id)
				elseif kind == "remove" then
					remove() -- inferred equivalent call
				end
			end,
			onMenuClosed = function()
				setMenuItemId(nil) -- inferred equivalent call
			end,
			onRemove = if onRemove ~= nil then remove else nil,
			onEdit = if onEdit ~= nil
				then function()
					onEdit(id)
				end
				else nil,

			onSteer = if onSteer ~= nil and flag
				then function()
					onSteer(id)
				end
				else nil,

			onInputBegan = function(input)
				onRowInputBegan(id, input)
			end,
			onHoverChanged = function(flag: boolean)
				setState3(function(id2: string?)
					if flag then
						return id
					end
					return if id2 ~= id then id2 else nil
				end)
			end,
		})
	end

	local enums = Foundation.Enums
	local countLabel = `{len} queued`

	local notice = promptQueue.notice
	local flag = len == 1 and not isPaused and not isDispatching and notice == nil
	local function onActivated()
		setIsOpen(function(flag: boolean)
			return not flag
		end)
	end
	local chevron = React.createElement(Foundation.Icon, {
		LayoutOrder = 3,
		name = if isOpen then enums.IconName.ChevronSmallDown else enums.IconName.ChevronSmallUp,
		size = enums.IconSize.XSmall,
	})
	local item = promptQueue.items[1]
	local headerLoadingOf = isHeaderLoadingOf(busy, isOpen, item) -- inferred equivalent call
	local text2 = headerTextOf(isOpen, isPaused, item) -- inferred equivalent call

	local count = trailingNode({
		isPaused = isPaused,
		isDispatching = isDispatching,
		isBusy = isBusy,
		busy = busy,
		onResume = promptQueue.onResume,
		countLabel = countLabel,
	})

	local element
	if len ~= 0 then
		element = React.createElement(
			View,
			{
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 32),
				onActivated = onActivated,
				tag = "row align-y-center gap-small padding-x-medium radius-medium",
				testId = "PromptQueuePanel.Toggle",
			},
			{
				Label = headerLabelNode({
					notice = notice,
					isLoading = headerLoadingOf,
					text = text2,
					isOpen = isOpen,
				}),
				Count = count,
				Chevron = chevron,
			}
		)
	end

	local children2 = { Header = if flag then nil else element }
	if len == 0 then
		children2.Dispatching = React.createElement(View, {
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 32),
			tag = "row align-y-center padding-x-medium",
			testId = "PromptQueuePanel.Dispatching",
		}, {
			Bar = React.createElement(Foundation.Skeleton, {
				Size = UDim2.new(0.5, 0, 0, 12),
				radius = enums.Radius.Small,
				testId = "PromptQueuePanel.Dispatching.Loading",
			}),
		})
	end
	if (isOpen or flag) and len > 0 then
		local yOffset = promptQueueDrag.computeTotalHeight(table.create(#current, 32), xxSmall)
		local flag2 = sum < yOffset
		children2.Scroller = React.createElement("ScrollingFrame", {
			LayoutOrder = 2,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, math.min(yOffset, sum)),
			CanvasSize = UDim2.new(0, 0, 0, yOffset),

			ScrollBarThickness = if flag2 then 3 else 0,
			ScrollBarImageColor3 = tokens.Color.Content.Muted.Color3,
			ScrollBarImageTransparency = tokens.Color.Content.Muted.Transparency,
			ScrollingDirection = Enum.ScrollingDirection.Y,

			ScrollingEnabled = not state2 and state6 == nil,
		}, {
			Rows = React.createElement(View, {
				ref = ref8,
				Size = UDim2.new(1, 0, 0, yOffset),
				tag = if state6 == nil then "col gap-xxsmall" else nil,
				testId = "PromptQueuePanel.Rows",
			}, children),
		})
	end

	if props.opensUpward == true then
		return React.createElement(View, {
			LayoutOrder = props.LayoutOrder,
			Size = UDim2.new(1, 0, 0, 32 + tokens.Padding.XXSmall * 2),

			ZIndex = if isOpen then 2 else 1,
			testId = "PromptQueuePanel",
		}, {
			List = React.createElement(View, {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),

				onActivated = noop,
				stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
				tag = "col size-full-0 auto-y padding-y-xxsmall radius-large stroke-standard stroke-default bg-surface-100",
				testId = "PromptQueuePanel.List",
			}, children2),
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col gap-xsmall size-full-0 auto-y",
		testId = "PromptQueuePanel",
	}, {
		List = React.createElement(
			View,
			{
				LayoutOrder = 1,
				tag = "col size-full-0 auto-y padding-y-xxsmall radius-large stroke-standard stroke-default",
				testId = "PromptQueuePanel.List",
			},
			children2
		),
	})
end

return PromptQueuePanel