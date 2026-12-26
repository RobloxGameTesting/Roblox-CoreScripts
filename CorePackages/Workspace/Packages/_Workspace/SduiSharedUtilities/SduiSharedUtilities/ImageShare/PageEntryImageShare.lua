local ContentProvider = game:GetService("ContentProvider")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")

local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local FFlagSduiImageShareLinkFallback = require(parent.SharedFlags).FFlagSduiImageShareLinkFallback
local FFlagSduiImageShareFunnelTelemetry = require(parent.SharedFlags).FFlagSduiImageShareFunnelTelemetry
local Foundation = require(parent.Foundation)
local Navigation = require(parent.Navigation)
local Promise = require(parent.Promise)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)

local defineFastInt = game:DefineFastInt("SduiImageShareRenderTimeoutSeconds", 5)
local SduiFeatureEntryPoint = require(SduiSharedUtilities.SduiFeatureEntryPoint)
local captureScreenshotToShareableFileAsync = require(script.Parent.captureScreenshotToShareableFileAsync)
local ImageShareError = require(script.Parent.ImageShareError)
local imageShareHosts = require(script.Parent.imageShareHosts)
local registerHost = imageShareHosts.registerHost

local useNavigation = Navigation.useNavigation
local useNavigationFocus = Navigation.useNavigationFocus
local useStyleSheet = Foundation.Hooks.useStyleSheet
local useTokens = Foundation.Hooks.useTokens

local clamped = math.max(defineFastInt, 1)

local function hasLaidOut(current): boolean
	if current == nil then
		return false
	end
	for _, guiObject in current:GetChildren() do
		if guiObject:IsA("GuiObject") and guiObject.AbsoluteSize.Y > 0 then
			return true
		end
	end
	return false
end

local function isShown(guiObject, current): boolean
	local guiObject2 = guiObject
	while guiObject2 ~= nil and guiObject2 ~= current do
		if guiObject2:IsA("GuiObject") and not guiObject2.Visible then
			return false
		end
		guiObject2 = guiObject2.Parent
	end
	return true
end

local function getImages(current)
	local guiObjects = {}
	for _, guiObject in current:GetDescendants() do
		if
			guiObject:IsA("ImageLabel") and guiObject.Image ~= "" and isShown(guiObject, current)
			or guiObject:IsA("ImageButton") and guiObject.Image ~= "" and isShown(guiObject, current)
		then
			table.insert(guiObjects, guiObject)
		end
	end

	return guiObjects
end

local function areImagesLoaded(images): boolean -- 1 equivalent call inferred from this helper
	for _, image in images do
		if not image.IsLoaded or image.AbsoluteSize.Y <= 0 then
			return false
		end
	end
	return true
end

local function waitForRender(ref, ref2, callback)
	local v = if FFlagSduiImageShareFunnelTelemetry then false else nil
	local endTime = os.clock() + clamped
	local images = {}
	local len = -1
	while os.clock() < endTime and not callback() do
		local current = ref.current
		if current ~= nil and hasLaidOut(ref2.current) then
			local images2 = getImages(current)
			local images3 = {}
			for _, image in images2 do
				if images[image] ~= image.Image then
					images[image] = image.Image
					table.insert(images3, image)
				end
			end
			if #images3 > 0 then
				task.spawn(function()
					pcall(function()
						ContentProvider:PreloadAsync(images3)
					end)
				end)
			end

			local flag = #images2 == len
			len = #images2
			if flag and areImagesLoaded(images2) then -- inferred equivalent call
				if not FFlagSduiImageShareFunnelTelemetry then
					break
				end
				v = true
				break
			end
		end

		task.wait(0.1)
	end
	if callback() then
		return v
	end
	if ref.current == nil or not hasLaidOut(ref2.current) then
		error(
			if FFlagSduiImageShareLinkFallback or FFlagSduiImageShareFunnelTelemetry then ImageShareError.new(
				ImageShareError.Reason.RenderTimeout,
				"PageEntryImageShare template did not lay out"
			) else "PageEntryImageShare template did not lay out"
		)
	end

	if callback() then
		return v
	end
	RunService.RenderStepped:Wait()

	if callback() then
		return v
	end
	RunService.RenderStepped:Wait()

	if callback() then
		return v
	end
	RunService.RenderStepped:Wait()

	return v
end

local function RouteBlurWatcher(p)
	local navigationFocus = useNavigationFocus()
	local ref = React.useRef(p.onBlur)
	ref.current = p.onBlur
	React.useEffect(function()
		if not navigationFocus then
			ref.current()
		end
	end, { navigationFocus })
	return nil
end

local function PageEntryImageShare(props)
	local tokens = useTokens()
	local hasNavigation = useNavigation() ~= nil
	local styleSheet = useStyleSheet()
	local state, setState = React.useState(nil)

	local state2, setState2 = React.useState(false)
	local ref = React.useRef(nil)

	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(0)
	local ref4 = React.useRef(true)
	local ref5 = React.useRef(nil)
	local ref6 = React.useRef(nil)
	local ref7 = React.useRef(nil)

	local function clearRequest() -- 5 equivalent calls inferred from this helper
		setState(nil)
	end

	local function cancelHold() -- 3 equivalent calls inferred from this helper
		local current = ref2.current
		ref2.current = nil
		if current ~= nil then
			current.reject(
				if FFlagSduiImageShareLinkFallback or FFlagSduiImageShareFunnelTelemetry then ImageShareError.new(
					ImageShareError.Reason.Cancelled,
					"PageEntryImageShare was cancelled"
				) else "PageEntryImageShare was cancelled"
			)
		end
	end

	local function finishCapture(current, result: string)
		local refCurrent = ref5.current
		if refCurrent ~= nil then
			refCurrent.DisplayOrder = -100
		end
		local holdSpinnerUntil = current.holdSpinnerUntil
		if holdSpinnerUntil == nil then
			clearRequest() -- inferred equivalent call
			current.resolve(result)
			return
		end
		local current2 = ref6.current
		if current2 ~= nil then
			current2.Enabled = true
		end
		ref2.current = current
		setState2(true)

		Promise.resolve(holdSpinnerUntil)
			:finally(function()
				if ref2.current ~= current then
					return
				end
				ref2.current = nil
				if ref4.current then
					setState2(false)
					clearRequest() -- inferred equivalent call
				end
				current.resolve(result)
			end)
			:catch(function() end)
	end

	local function holdFailedCapture(current, holdSpinnerUntil, result)
		local refCurrent = ref6.current
		if refCurrent ~= nil then
			refCurrent.Enabled = true
		end
		ref2.current = current
		setState2(true)
		Promise.resolve(holdSpinnerUntil)
			:finally(function()
				if ref2.current ~= current then
					return
				end
				ref2.current = nil
				if ref4.current then
					setState2(false)
					clearRequest() -- inferred equivalent call
				end
				current.reject(result)
			end)
			:catch(function() end)
	end

	React.useEffect(function()
		ref4.current = true
		return function()
			ref4.current = false
			cancelHold() -- inferred equivalent call
			local current = ref.current

			if current ~= nil and not current.started then
				ref.current = nil

				current.reject(
					if FFlagSduiImageShareLinkFallback or FFlagSduiImageShareFunnelTelemetry then ImageShareError.new(
						ImageShareError.Reason.Cancelled,
						"PageEntryImageShare was unmounted"
					) else "PageEntryImageShare was unmounted"
				)
			end
		end
	end, {})

	React.useEffect(function()
		return registerHost(props.configKey, function(identifier: string, data)
			return Promise.new(function(resolve, reject)
				if not ref4.current then
					reject(
						if FFlagSduiImageShareLinkFallback or FFlagSduiImageShareFunnelTelemetry then ImageShareError.new(
							ImageShareError.Reason.Cancelled,
							"PageEntryImageShare was unmounted"
						) else "PageEntryImageShare was unmounted"
					)

					return
				end
				if ref.current ~= nil then
					reject(
						if FFlagSduiImageShareLinkFallback or FFlagSduiImageShareFunnelTelemetry then ImageShareError.new(
							ImageShareError.Reason.AlreadyInProgress,
							"An image share is already in progress"
						) else "An image share is already in progress"
					)

					return
				end
				ref3.current += 1
				local current = {
					id = ref3.current,
					identifier = identifier,
					resolve = resolve,
					reject = reject,
					started = false,
					captureBackgroundColor = if data ~= nil then data.captureBackgroundColor else nil,
					captureBackgroundImage = if data ~= nil then data.captureBackgroundImage else nil,
					holdSpinnerUntil = if data ~= nil then data.holdSpinnerUntil else nil,
					holdSpinnerOnFailure =
						if FFlagSduiImageShareLinkFallback and data ~= nil then data.holdSpinnerOnFailure else nil,

					onRendered = if FFlagSduiImageShareFunnelTelemetry and data ~= nil then data.onRendered else nil,

					onCaptured = if FFlagSduiImageShareFunnelTelemetry and data ~= nil then data.onCaptured else nil,
				}

				ref.current = current
				cancelHold() -- inferred equivalent call
				setState2(false)
				setState(current)
			end)
		end)
	end, { props.configKey })

	React.useEffect(function()
		if state == nil then
			return nil
		end
		local state3 = state
		state3.started = true

		local current = ref6.current
		if current ~= nil then
			current.Enabled = true
		end
		local refCurrent = ref5.current
		if refCurrent ~= nil then
			refCurrent.DisplayOrder = -100
		end

		local flag = false
		task.spawn(function()
			local success, result = pcall(function()
				local result = waitForRender(ref5, ref7, function()
					return flag
				end)
				if flag then
					error("PageEntryImageShare was cancelled")
				end

				local onRendered = if FFlagSduiImageShareFunnelTelemetry then state3.onRendered else nil
				if onRendered ~= nil and result ~= nil then
					pcall(onRendered, result)
				end

				local current = ref6.current
				if current ~= nil then
					current.Enabled = false
				end
				local refCurrent = ref5.current
				if refCurrent ~= nil then
					refCurrent.DisplayOrder = 100
				end
				return captureScreenshotToShareableFileAsync({
					keepVisible = refCurrent,
					isCancelled = function()
						return flag
					end,
				})
			end)

			local onCaptured = if FFlagSduiImageShareFunnelTelemetry then state3.onCaptured else nil
			if success and not flag and onCaptured ~= nil then
				pcall(onCaptured)
			end

			if ref.current == state3 then
				ref.current = nil
			end
			if not success or flag then
				local current = ref5.current
				if current ~= nil then
					current.DisplayOrder = -100
				end
				local refCurrent = ref6.current
				if refCurrent ~= nil then
					refCurrent.Enabled = false
				end
			end

			if success and not flag and ref4.current then
				finishCapture(state3, result)
			elseif success and not flag then
				state3.resolve(result)
			elseif
				FFlagSduiImageShareLinkFallback
				and not flag
				and ref4.current
				and state3.holdSpinnerOnFailure == true
				and state3.holdSpinnerUntil ~= nil
			then
				holdFailedCapture(state3, state3.holdSpinnerUntil, result)
			else
				if ref4.current then
					clearRequest() -- inferred equivalent call
				end

				state3.reject(
					if flag and (FFlagSduiImageShareLinkFallback or FFlagSduiImageShareFunnelTelemetry) then ImageShareError.new(
						ImageShareError.Reason.Cancelled,
						"PageEntryImageShare was cancelled"
					) else flag and "PageEntryImageShare was cancelled" or result
				)
			end
		end)

		return function()
			flag = true
		end
	end, { state })

	local function handleRouteBlur()
		clearRequest() -- inferred equivalent call
		cancelHold() -- inferred equivalent call
		setState2(false)
	end

	local routeBlurWatcher
	if hasNavigation then
		routeBlurWatcher = React.createElement(RouteBlurWatcher, { onBlur = handleRouteBlur })
	end

	if state == nil then
		return React.createElement(React.Fragment, nil, { RouteBlurWatcher = routeBlurWatcher })
	end

	local element = React.createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, {
		Content = React.createElement(SduiFeatureEntryPoint, {
			ref = ref7,
			configKey = props.configKey,
			identifier = state.identifier,
			appPage = props.appPage,
			shouldDisplayLoading = false,
			shouldDisplayError = false,
			Size = UDim2.fromScale(1, 1),
			AutomaticSize = Enum.AutomaticSize.None,
		}),

		InputSink = React.createElement("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 2,
			Active = true,
		}),
	})

	local elements = {}
	elements[`Entry{state.id}`] = element

	local portal = ReactRoblox.createPortal(
		React.createElement(React.Fragment, nil, {
			SduiImageShareSpinner = React.createElement("ScreenGui", {
				ref = ref6,
				Enabled = true,
				DisplayOrder = 100,
				IgnoreGuiInset = true,
				ResetOnSpawn = false,
			}, {
				FoundationStyleLink = React.createElement("StyleLink", { StyleSheet = styleSheet }),

				Scrim = React.createElement("TextButton", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					AutoButtonColor = false,
					Text = "",
				}, {
					Spinner = React.createElement(Foundation.Loading, {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
					}),
				}),
			}),
			SduiImageShareSurface = if state2
				then nil
				else React.createElement("ScreenGui", {
					ref = ref5,
					DisplayOrder = -100,
					IgnoreGuiInset = true,
					ResetOnSpawn = false,
					ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
				}, {
					FoundationStyleLink = React.createElement("StyleLink", {
						StyleSheet = styleSheet,
					}),

					Background = React.createElement("ImageLabel", {
						Size = UDim2.fromScale(1, 1),
						BackgroundColor3 = state.captureBackgroundColor or tokens.Color.Surface.Surface_0.Color3,
						BackgroundTransparency = 0,
						BorderSizePixel = 0,
						Image = state.captureBackgroundImage or "",
						ScaleType = Enum.ScaleType.Crop,
						ZIndex = 1,
					}, elements),
				}),
		}),
		CoreGui
	)
	return React.createElement(React.Fragment, nil, {
		RouteBlurWatcher = routeBlurWatcher,
		Portal = portal,
	})
end

return React.memo(PageEntryImageShare)