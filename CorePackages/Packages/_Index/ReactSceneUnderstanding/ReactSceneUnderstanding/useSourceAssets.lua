local ReactSceneUnderstanding = script:FindFirstAncestor("ReactSceneUnderstanding")

local React = require(ReactSceneUnderstanding.Parent.React)
local SceneUnderstanding = require(ReactSceneUnderstanding.Parent.SceneUnderstanding)
local SceneAnalysisContext = require(ReactSceneUnderstanding.SceneAnalysisContext)
local useCurrentCamera = require(ReactSceneUnderstanding.useCurrentCamera)
local useCameraState = require(ReactSceneUnderstanding.useCameraState)
local enums = require(ReactSceneUnderstanding.enums)

local getSourceAssetsInView = SceneUnderstanding.getSourceAssetsInView
local getSourceAssetsInRange = SceneUnderstanding.getSourceAssetsInRange
local useCallback = React.useCallback
local useEffect = React.useEffect

local function useSourceAssets(p)
	local currentCamera = useCurrentCamera()

	local result = SceneAnalysisContext.use()
	local cameraState = useCameraState(currentCamera)

	local callback = useCallback(
		function(list, list2): boolean
			if #list2 == #list then
				for _, item in list do
					if not table.find(list2, item) then
						return true
					end
				end

				return false
			end
			return true
		end,
		{}
	)

	local callback2 = useCallback(function()
		local sourceAssetsInView = getSourceAssetsInView(currentCamera, if p then p.viewportQueryOptions else nil)
		result.setAssetsInView(function(p)
			return if callback(p, sourceAssetsInView) then sourceAssetsInView else p
		end)

		local sourceAssetsInRange = getSourceAssetsInRange(
			currentCamera.CFrame.Position,
			if p then p.rangeQueryOptions else nil
		)
		result.setAssetsInRange(function(p)
			return if callback(p, sourceAssetsInRange) then sourceAssetsInRange else p
		end)
	end, { currentCamera, p, result })

	useEffect(function()
		local descendantAddedConnection = workspace.DescendantAdded:Connect(function(descendant)
			if SceneUnderstanding.isSourceAsset(descendant) then
				callback2()
			end
		end)

		callback2()

		return function()
			descendantAddedConnection:Disconnect()
		end
	end, { callback2 })

	useEffect(function()
		if cameraState == enums.CameraState.Idle then
			callback2()
		end
	end, { cameraState })

	return {
		assetsInRange = result.assetsInRange,
		assetsInView = result.assetsInView,
	}
end

return useSourceAssets