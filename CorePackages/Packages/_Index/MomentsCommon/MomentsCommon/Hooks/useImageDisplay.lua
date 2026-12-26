local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local ContentProvider = game:GetService("ContentProvider")

local React = require(parent.React)

local Signal = require(MomentsCommon.Utils.Signal)

local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef
local useToggleState = require(MomentsCommon.Hooks.useToggleState)

local function useImageDisplay(_: boolean, imageContent)
	local ref = useRef(nil)
	local ref2 = useRef(nil)

	local ref3 = useRef(false)

	local ref4 = useRef(Signal.new())

	local toggleState = useToggleState(false)

	useEffect(function()
		local current = ref.current
		if not current then
			return
		end

		if imageContent then
			ref3.current = false

			if imageContent.SourceType == Enum.ContentSourceType.Uri then
				ref2.current = imageContent.Uri
				task.spawn(function()
					ContentProvider:PreloadAsync({ imageContent.Uri }, function(_, assetFetchStatus)
						if ref2.current ~= imageContent.Uri then
							return
						end

						if assetFetchStatus == Enum.AssetFetchStatus.Success then
							ref3.current = true
							ref4.current:fire()
						end
					end)
				end)
			end

			if imageContent.SourceType == Enum.ContentSourceType.Object then
				ref3.current = true
				ref4.current:fire()
			end

			current.ImageContent = imageContent
		end
	end, { toggleState.enabled, imageContent })

	local updateRef = useCallback(function(current)
		toggleState.toggle()
		ref.current = current
	end, { toggleState.toggle })

	return {
		isLoadedRef = ref3,
		onImageLoadedSignalRef = ref4,
		ref = ref,
		updateRef = updateRef,
	}
end

return useImageDisplay