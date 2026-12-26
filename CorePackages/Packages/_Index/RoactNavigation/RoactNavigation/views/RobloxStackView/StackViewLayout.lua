-- 12 of 13 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there; others: getDerivedStateFromProps

local RobloxStackView = script.Parent
local views = RobloxStackView.Parent
local root = views.Parent
local Packages = root.Parent

local LuauPolyfill = require(Packages.LuauPolyfill)
local Object = LuauPolyfill.Object
local React = require(Packages.React)
local StackPresentationStyle = require(RobloxStackView.StackPresentationStyle)
local StackViewTransitionConfigs = require(RobloxStackView.StackViewTransitionConfigs)
local StackViewOverlayFrame = require(RobloxStackView.StackViewOverlayFrame)
local StackViewCard = require(RobloxStackView.StackViewCard)
local SceneView = require(views.SceneView)

local defaultScreenOptions = {
	absorbInput = true,
	absorbInputSelectable = true,
	overlayEnabled = false,
	overlayColor3 = Color3.new(0, 0, 0),
	overlayTransparency = 0.7,

	renderOverlay = function(navigationOptions, initialTransitionValue, transitionChangedSignal)
		return React.createElement(StackViewOverlayFrame, {
			navigationOptions = navigationOptions,
			initialTransitionValue = initialTransitionValue,
			transitionChangedSignal = transitionChangedSignal,
		})
	end,
	transparent = false,
}

local function calculateTransitionValue(index, position): number -- 2 equivalent calls inferred from this helper
	return math.max(math.min(1 + position - index, 1), 0)
end

local StackViewLayout = React.Component:extend("StackViewLayout")

function StackViewLayout:init()
	self:setState({})
	local startingIndex = self.props.transitionProps.navigation.state.index

	self._isMounted = false
	self._positionLastValue = startingIndex

	function self._renderScene(scene)
		return self:_renderInnerScene(scene)
	end

	function self._subscribeToOverlayUpdates(callback)
		local position = self.props.transitionProps.position
		local index = self.props.transitionProps.scene.index

		return position:onStep(function(position)
			callback(calculateTransitionValue(index, position)) -- inferred equivalent call
		end)
	end
end

function StackViewLayout:_renderCard(scene, navigationOptions)
	local transitionProps = self.props.transitionProps
	local lastTransitionProps = self.props.lastTransitionProps
	local transitionConfig = self.state.transitionConfig

	local cardColor3 = navigationOptions.cardColor3
	local overlayEnabled = navigationOptions.overlayEnabled
	local transparent = navigationOptions.transparent

	local initialPositionValue = transitionProps.scene.index
	if lastTransitionProps then
		initialPositionValue = lastTransitionProps.scene.index
	end

	local cardInterpolationProps = {}
	local screenInterpolator = transitionConfig.screenInterpolator
	if screenInterpolator then
		cardInterpolationProps = screenInterpolator(Object.assign(table.clone(transitionProps), {
			initialPositionValue = initialPositionValue,
			scene = scene,
		}))
	end

	return React.createElement(
		StackViewCard,
		Object.assign(table.clone(transitionProps), cardInterpolationProps, {
			key = "card_" .. tostring(scene.key),
			scene = scene,
			renderScene = self._renderScene,
			cardColor3 = if overlayEnabled or transparent then nil else cardColor3,
		})
	)
end

function StackViewLayout:_renderInnerScene(scene)
	local navigation = scene.descriptor.navigation

	local sceneComponent = scene.descriptor.getComponent()
	local screenProps = self.props.screenProps

	return React.createElement(SceneView, {
		screenProps = screenProps,
		navigation = navigation,
		component = sceneComponent,
	})
end

function StackViewLayout:render()
	local transitionProps = self.props.transitionProps
	local topMostOpaqueSceneIndex = self.state.topMostOpaqueSceneIndex
	local scenes = transitionProps.scenes

	local renderedScenes = {}

	for _, scene in scenes do
		local cardObscured = topMostOpaqueSceneIndex > scene.index and not scene.isActive

		local screenOptions
		if scene.descriptor.options then
			screenOptions = Object.assign(table.clone(defaultScreenOptions), scene.descriptor.options)
		else
			screenOptions = table.clone(defaultScreenOptions)
		end
		local overlayEnabled = screenOptions.overlayEnabled
		local absorbInput = screenOptions.absorbInput
		local absorbInputSelectable = screenOptions.absorbInputSelectable
		local renderOverlay = screenOptions.renderOverlay

		local stationaryContent
		if overlayEnabled then
			stationaryContent = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				BorderSizePixel = 0,
				ZIndex = 1,
			}, {
				Overlay = renderOverlay(
					screenOptions,
					calculateTransitionValue(scene.index, self._positionLastValue), -- inferred equivalent call
					self._subscribeToOverlayUpdates
				),
			})
		end

		local absorbInputElement
		if not cardObscured and absorbInput then
			absorbInputElement = React.createElement("TextButton", {
				Active = true,
				Selectable = absorbInputSelectable,
				AutoButtonColor = false,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 1, 0),
				Text = " ",
				ZIndex = 2 * scene.index - 1,
			})
		end

		local renderedScene = React.createElement(React.Fragment, {}, {
			AbsorbInput = absorbInputElement,
			[tostring(scene.index)] = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ClipsDescendants = false,
				ZIndex = 2 * scene.index,
				Visible = not cardObscured,
			}, {
				StationaryContent = stationaryContent,
				DynamicContent = React.createElement("Frame", {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					ClipsDescendants = false,
					BorderSizePixel = 0,
					ZIndex = 2,
				}, {
					["card_" .. scene.key] = self:_renderCard(scene, screenOptions),
				}),
			}),
		})

		renderedScenes[tostring(scene.key)] = renderedScene
	end

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		BorderSizePixel = 0,
	}, renderedScenes)
end

function StackViewLayout.getDerivedStateFromProps(data, _)
	local transitionProps = data.transitionProps
	local scenes = transitionProps.scenes
	local state = transitionProps.navigation.state
	local isTransitioning = state.isTransitioning
	local len = #scenes

	local isModal = data.mode == StackPresentationStyle.Modal or data.mode == StackPresentationStyle.Overlay

	local topMostOpaqueSceneIndex = 0

	for i = len, 1, -1 do
		local scene = scenes[i]
		local v
		if scene.descriptor.options then
			v = Object.assign(table.clone(defaultScreenOptions), scene.descriptor.options)
		else
			v = table.clone(defaultScreenOptions)
		end

		local transparent = v.transparent or isModal and v.overlayEnabled
		if not (transparent or isTransitioning and i == len) then
			topMostOpaqueSceneIndex = i
			break
		end
	end

	return {
		topMostOpaqueSceneIndex = topMostOpaqueSceneIndex,
		transitionConfig = StackViewTransitionConfigs.getTransitionConfig(
			data.transitionConfig,
			data.transitionProps,
			data.lastTransitionProps,
			data.mode
		),
	}
end

function StackViewLayout:didMount()
	self._isMounted = true

	self._positionDisconnector = self.props.transitionProps.position:onStep(function(...)
		self:_onPositionStep(...)
	end)
end

function StackViewLayout:willUnmount()
	self._isMounted = false

	if self._positionDisconnector then
		self._positionDisconnector()
		self._positionDisconnector = nil
	end
end

function StackViewLayout:didUpdate(oldProps)
	local position = self.props.transitionProps.position

	if position ~= oldProps.transitionProps.position then
		self._positionDisconnector()
		self._positionDisconnector = position:onStep(function(...)
			self:_onPositionStep(...)
		end)
	end
end

function StackViewLayout:_onPositionStep(value)
	if self._isMounted then
		self._positionLastValue = value
	end
end

return StackViewLayout