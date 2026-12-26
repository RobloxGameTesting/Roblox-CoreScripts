local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local React = require(parent.React)
local Responsive = require(parent.Responsive)
local useIsTvRemoteDevice = require(parent.RoactUtils).Hooks.useIsTvRemoteDevice

local FFlagSplitPaneMicroGamepadPointerControls = require(parent.SharedFlags).FFlagSplitPaneMicroGamepadPointerControls

local SplitPaneEducationalTourSteps = require(script.Parent.SplitPaneEducationalTourSteps)
local getSplitPaneEducationalTourVideoAssetId = require(script.Parent.getSplitPaneEducationalTourVideoAssetId)

local function getPreloadAssetIds(flag: boolean)
	local splitPaneEducationalTourVideoAssetIds = {}
	local splitPaneEducationalTourVideoAssetIdSet = {}
	local function add(splitPaneEducationalTourVideoAssetId: string) -- 2 equivalent calls inferred from this helper
		if not splitPaneEducationalTourVideoAssetIdSet[splitPaneEducationalTourVideoAssetId] then
			splitPaneEducationalTourVideoAssetIdSet[splitPaneEducationalTourVideoAssetId] = true
			table.insert(splitPaneEducationalTourVideoAssetIds, splitPaneEducationalTourVideoAssetId)
		end
	end
	for k, splitPaneEducationalTourStep in SplitPaneEducationalTourSteps do
		add(getSplitPaneEducationalTourVideoAssetId(splitPaneEducationalTourStep, flag, false)) -- inferred equivalent call
		if k == 1 then
			add(getSplitPaneEducationalTourVideoAssetId(splitPaneEducationalTourStep, flag, true)) -- inferred equivalent call
		end
	end
	return splitPaneEducationalTourVideoAssetIds
end

local function useSplitPaneEducationalTourVideoPreload(flag: boolean, p)
	local isTvRemoteDevice = if FFlagSplitPaneMicroGamepadPointerControls then useIsTvRemoteDevice() else false

	local flag2 = Responsive.usePreferredInput() == Responsive.Input.Directional and not isTvRemoteDevice

	local ref = React.useRef(false)

	React.useEffect(function()
		if not flag or ref.current then
			return
		end
		ref.current = true

		local v = p or game:GetService("ContentProvider")
		local preloadAssetIds = getPreloadAssetIds(flag2)
		task.spawn(function()
			pcall(function()
				v:PreloadAsync(preloadAssetIds)
			end)
		end)
	end, { flag, flag2, p })
end

return useSplitPaneEducationalTourVideoPreload