local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local ModelViewport = require(parent.ModelViewport)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local FFlagAvatarWorkshopPreviewAnimations = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopPreviewAnimations)
local FFlagAvatarWorkshopPreviewCategoryFocus = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopPreviewCategoryFocus)
local FFlagAvatarWorkshopPreviewPanZoom = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopPreviewPanZoom)
local AvatarPreviewConstants = require(script.Parent.AvatarPreviewConstants)
local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local PreBuildFilterTypes = require(AvatarWorkshop.PreBuildFilters.PreBuildFilterTypes)
local AvatarPreviewUtils = require(script.Parent.AvatarPreviewUtils)
local AvatarPreviewView = require(script.Parent.AvatarPreviewView)
local InventoryPagesData = require(AvatarWorkshop.Constants.InventoryPagesData)
local applyPreBuildFilters = require(script.Parent.applyPreBuildFilters)
local createAvatarModelPool = require(script.Parent.createAvatarModelPool)
local createPreviewAnimationPlayer = require(script.Parent.createPreviewAnimationPlayer)
local createUiStateStore = require(AvatarWorkshop.Stores.Creators.createUiStateStore)
local getUiStateStore = require(AvatarWorkshop.Stores.Getters.getUiStateStore)
local useAvatarPreviewFocus = require(script.Parent.useAvatarPreviewFocus)

local v = {}

local function isSameBuild(p, p2): boolean -- 1 equivalent call inferred from this helper
	return p ~= nil
		and p.avatarState.humanoidDescription == p2.avatarState.humanoidDescription
		and p.avatarState.rigType == p2.avatarState.rigType
		and p.preBuildFilters == p2.preBuildFilters
end

local function getFilteredState(currentValue)
	if not currentValue.isFiltered then
		local filterWaiters = currentValue.filterWaiters
		if filterWaiters then
			table.insert(filterWaiters, coroutine.running())
			coroutine.yield()
		else
			local filterWaiters2 = {}
			currentValue.filterWaiters = filterWaiters2
			local success, result = pcall(applyPreBuildFilters, currentValue.avatarState, currentValue.preBuildFilters)
			currentValue.isFiltered = true
			if success then
				currentValue.filteredState = result
			else
				currentValue.filterError = result
			end
			currentValue.filterWaiters = nil
			for _, callback in filterWaiters2 do
				task.spawn(callback)
			end
		end
	end
	if currentValue.filterError ~= nil then
		error(currentValue.filterError, 0)
	end
	return currentValue.filteredState
end

local v2 = { fieldOfViewDeg = AvatarPreviewConstants.FieldOfViewDeg }

local transition = {
	duration = 0.5,
	easingStyle = Enum.EasingStyle.Quad,
	easingDirection = Enum.EasingDirection.InOut,
}

local v3 = { rotation = ModelViewport.RotationMode.Yaw }

local v4 = {
	rotation = ModelViewport.RotationMode.Yaw,
	zoom = AvatarPreviewConstants.PanZoom.zoom,
	pan = AvatarPreviewConstants.PanZoom.pan,
}

local function useAvatarPreviewViewModel(props)
	local model, setModel = React.useState(nil)
	local followsCategory = FFlagAvatarWorkshopPreviewCategoryFocus and props.followsCategory == true

	local state, setState
	if FFlagAvatarWorkshopPreviewCategoryFocus then
		state, setState = React.useState(nil)
	end

	local focus = if FFlagAvatarWorkshopPreviewCategoryFocus
		then useAvatarPreviewFocus(
			props.pageData,
			state or props.avatarState,
			if followsCategory then model else nil
		)
		else nil

	local v5 = if FFlagAvatarWorkshopPreviewCategoryFocus
		then React.useMemo(function()
			return {
				fieldOfViewDeg = AvatarPreviewConstants.FieldOfViewDeg,
				focus = focus,
				transition = transition,
			}
		end, { focus })
		else nil
	local framing = if followsCategory and v5 then v5 else v2
	local modelViewport = ModelViewport.useModelViewport({
		model = model,
		framing = framing,
		interaction = if FFlagAvatarWorkshopPreviewPanZoom and followsCategory and props.allowsPanZoom then v4 else v3,
	})

	local sceneRefs = modelViewport.sceneRefs
	local refit = modelViewport.refit
	local isLoading, setIsLoading = React.useState(true)
	local ref = React.useRef(nil)

	local ref2 = if FFlagAvatarWorkshopPreviewCategoryFocus then React.useRef(followsCategory) else nil
	if ref2 then
		ref2.current = followsCategory
	end

	local setState2 = if FFlagAvatarWorkshopPreviewCategoryFocus then setState else nil
	local ref3 = React.useRef(props.onBuildFailed)
	ref3.current = props.onBuildFailed
	local playsPreviewAnimations = FFlagAvatarWorkshopPreviewAnimations and props.playsPreviewAnimations == true
	local current
	local v6
	local ref4
	if playsPreviewAnimations then
		local signalState = SignalsReact.useSignalState(getUiStateStore)
		current = SignalsReact.useSignalState(signalState.getPreviewAnimationRequest)

		local ref5 = React.useRef(current)
		ref5.current = current
		v6 = ref5

		ref4 = React.useRef(nil)
	end

	React.useEffect(function()
		local avatarModelPool = createAvatarModelPool()
		local previewAnimationPlayer = if playsPreviewAnimations then createPreviewAnimationPlayer() else nil
		local currentValue
		local flag = false
		local foundFilteredState
		local done = false
		local lastResult

		local current
		local foundValue
		local v

		local currentFilteredState

		local function showSpinnerIfNeeded(p, p2) -- 2 equivalent calls inferred from this helper
			local v = p == nil
				or p.rigType ~= p2.rigType
				or AvatarPreviewUtils.needsClusterComposition(p2, p.humanoidDescription)
			if v then
				setIsLoading(true)
			end
		end

		local function showSpinner()
			setIsLoading(true)
		end

		local function runBuilds()
			flag = true
			while currentValue and not done do
				local currentValue2 = currentValue
				currentValue = nil
				currentFilteredState = nil

				local currentFilteredState2
				local success, result = pcall(function()
					local filteredState = getFilteredState(currentValue2)

					if done then
						return nil
					end
					currentFilteredState2 = filteredState
					currentFilteredState = filteredState

					showSpinnerIfNeeded(foundFilteredState, filteredState) -- inferred equivalent call
					local current = sceneRefs.worldModel.current
					return if current then avatarModelPool.build(filteredState, current, showSpinner) else nil
				end)

				if done then
					break
				end

				local result2 = if success then result else nil
				if result2 then
					if result2 == lastResult then
						refit()
					else
						lastResult = result2
						setModel(result2)
					end
					if previewAnimationPlayer and v6 then
						current = v6.current
						previewAnimationPlayer.play(result2, current)
					else
						local success2, result3 = pcall(AvatarPreviewUtils.playIdleAnimation, result2)
						if not success2 then
							warn("AvatarPreview failed to play the idle animation:", result3)
						end
					end
					foundFilteredState = currentFilteredState2
					if ref2 and setState and ref2.current and currentFilteredState2 then
						setState(currentFilteredState2)
					end
					foundValue = currentValue2
				else
					if not currentValue then
						v = foundValue

						if
							FFlagAvatarWorkshopPreviewAnimations
							and previewAnimationPlayer
							and v6
							and lastResult
							and v6.current ~= current
						then
							current = v6.current
							previewAnimationPlayer.play(lastResult, current)
						end
					end
					if not success then
						warn("AvatarPreview failed to build the avatar:", result)
						local refCurrent = ref3.current
						if refCurrent then
							local success2, result3 = pcall(function()
								refCurrent(currentValue2.avatarState)
							end)
							if not success2 then
								warn("AvatarPreview onBuildFailed threw:", result3)
							end
						end
					end
				end
				if not currentValue then
					setIsLoading(false)
				end
			end
			currentFilteredState = nil
			flag = false
		end

		if FFlagAvatarWorkshopPreviewAnimations and previewAnimationPlayer and ref4 and v6 then
			function ref4.current()
				if currentValue or flag then
					if v6.current == nil and lastResult then
						current = nil
						previewAnimationPlayer.play(lastResult, nil)
					end
				elseif lastResult then
					current = v6.current
					previewAnimationPlayer.play(lastResult, current)
				end
			end
		end

		ref.current = {
			schedule = function(p)
				if isSameBuild(v, p) then -- inferred equivalent call
					return
				end
				v = p
				currentValue = p

				if flag then
					task.spawn(function()
						local success, result = pcall(getFilteredState, p)
						if not success or done or currentValue ~= p then
							return
						end

						showSpinnerIfNeeded(currentFilteredState or foundFilteredState, result) -- inferred equivalent call
					end)
				else
					task.spawn(runBuilds)
				end
			end,
		}

		return function()
			done = true
			ref.current = nil
			if ref4 then
				ref4.current = nil
			end
			if previewAnimationPlayer then
				previewAnimationPlayer.destroy()
			end
			avatarModelPool.destroy()
		end
	end, { refit, sceneRefs.worldModel, setState2 })

	React.useEffect(function()
		local current = sceneRefs.viewportFrame.current
		if not current then
			return nil
		end
		local result
		local function restoreWindowDrag() -- 2 equivalent calls inferred from this helper
			if result then
				result.Interactable = true
				result = nil
			end
		end
		local mouseEnterConnection = current.MouseEnter:Connect(function()
			restoreWindowDrag() -- inferred equivalent call
			result = AvatarPreviewUtils.disableChromeWindowDrag(current)
		end)
		local mouseLeaveConnection = current.MouseLeave:Connect(restoreWindowDrag)
		return function()
			mouseEnterConnection:Disconnect()
			mouseLeaveConnection:Disconnect()
			restoreWindowDrag() -- inferred equivalent call
		end
	end, { sceneRefs.viewportFrame })

	local preBuildFilters = props.preBuildFilters or v
	React.useEffect(function()
		local current = ref.current
		if current then
			current.schedule({
				avatarState = props.avatarState,
				preBuildFilters = preBuildFilters,
			})
		end
	end, { props.avatarState, preBuildFilters })

	if FFlagAvatarWorkshopPreviewAnimations and playsPreviewAnimations then
		React.useEffect(function()
			local current = if ref4 then ref4.current else nil
			if current then
				current()
			end
		end, { current })
	end

	return {
		sceneRefs = sceneRefs,
		inputHandlers = modelViewport.inputHandlers,
		isLoading = isLoading,
		LayoutOrder = props.LayoutOrder,
	}
end

return useAvatarPreviewViewModel