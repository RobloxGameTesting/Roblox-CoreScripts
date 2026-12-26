local AvatarViewport = script:FindFirstAncestor("AvatarViewport")
local parent = AvatarViewport.Parent

local React = require(parent.React)

local Types = require(AvatarViewport.Types)

local function destroyLoadedModel(ref) -- 2 equivalent calls inferred from this helper
	local current = ref.current
	if current then
		current:Destroy()
		ref.current = nil
	end
end

local function useViewportModelLoader(data)
	local isLoading, setIsLoading = React.useState(true)
	local isReady, setIsReady = React.useState(false)
	local model, setModel = React.useState(nil)
	local ref = React.useRef(0)
	local ref2 = React.useRef(nil)

	local ref3 = React.useRef(data.onModelReady)
	local ref4 = React.useRef(data.onLoadFailed)
	ref3.current = data.onModelReady
	ref4.current = data.onLoadFailed

	local callback = React.useCallback(function(flag: boolean)
		local modelSource = data.modelSource
		ref.current += 1
		local current = ref.current

		if flag then
			setIsLoading(true)
		end
		setIsReady(false)
		setModel(nil)
		destroyLoadedModel(ref2) -- inferred equivalent call

		task.spawn(function()
			local function isCancelled(): boolean -- 1 equivalent call inferred from this helper
				return ref.current ~= current
			end

			local modelSource2 = modelSource({ isCancelled = isCancelled })
			if isCancelled() then -- inferred equivalent call
				if modelSource2 and modelSource2.model then
					modelSource2.model:Destroy()
				end
				return
			end

			if not modelSource2 then
				if flag then
					setIsLoading(false)
				end
				if ref4.current then
					ref4.current()
				end
				return
			end

			local worldModelRefCurrent = data.worldModelRef.current
			if not worldModelRefCurrent then
				modelSource2.model:Destroy()
				if flag then
					setIsLoading(false)
				end
				return
			end

			modelSource2.model.Parent = worldModelRefCurrent
			ref2.current = modelSource2.model
			setModel(modelSource2.model)
			setIsReady(true)
			if flag then
				setIsLoading(false)
			end
			if ref3.current then
				ref3.current(modelSource2)
			end
		end)
	end, { data.modelSource, data.worldModelRef })

	React.useLayoutEffect(function()
		callback(true)
		return function()
			ref.current += 1
			setIsReady(false)
			setModel(nil)
			destroyLoadedModel(ref2) -- inferred equivalent call
		end
	end, { callback })

	return {
		isLoading = isLoading,
		isReady = isReady,
		model = model,
	}
end

return useViewportModelLoader