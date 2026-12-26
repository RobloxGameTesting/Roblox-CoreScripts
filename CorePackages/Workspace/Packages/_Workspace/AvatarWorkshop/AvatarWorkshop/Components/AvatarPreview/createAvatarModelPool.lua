local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local AvatarViewport = require(parent.AvatarViewport)

local AvatarModelBuilder = require(script.Parent.AvatarModelBuilder)
local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local AvatarPreviewUtils = require(script.Parent.AvatarPreviewUtils)
local runAndWaitForClusterComposition = require(script.Parent.runAndWaitForClusterComposition)

local function finishModelSetup(model) -- 1 equivalent call inferred from this helper
	local humanoid = AvatarViewport.ModelSources.finishModelSetup(model).humanoid
	if humanoid then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
end

local function createAvatarModelPool(p)
	local v = p or AvatarModelBuilder
	local modelsByRigType = {}
	local humanoidDescriptionsByRigType = {}
	local flag = false

	local function acquireModel(humanoidDescription, rigType) -- 1 equivalent call inferred from this helper
		local model = modelsByRigType[rigType]
		if model then
			return model, true
		end

		local model2 = v.createModel(humanoidDescription, rigType)
		if flag then
			model2:Destroy()
			return nil, false
		end

		local model3 = modelsByRigType[rigType]
		if model3 then
			model2:Destroy()
			return model3, true
		end
		finishModelSetup(model2) -- inferred equivalent call

		modelsByRigType[rigType] = model2
		return model2, false
	end

	local function build(data, parent, callback)
		local humanoidDescription = v.applyDefaultClothing(data.humanoidDescription)
		if flag then
			return nil
		end
		local rigType = data.rigType
		local model, v2 = acquireModel(humanoidDescription, rigType) -- inferred equivalent call
		if not model then
			return nil
		end

		local models = {}
		for k, model2 in modelsByRigType do
			if k ~= rigType and model2.Parent ~= nil then
				model2.Parent = nil
				table.insert(models, model2)
			end
		end
		local flag2 = model.Parent == parent

		local humanoid = model:FindFirstChildOfClass("Humanoid")
		local function present() -- 1 equivalent call inferred from this helper
			model.Parent = parent
			if v2 and humanoid then
				v.applyDescription(humanoid, humanoidDescription)
			end
		end

		local v3 = {
			humanoidDescription = humanoidDescription,
			rigType = rigType,
			gearId = data.gearId,
		}
		local success, result = pcall(function()
			if humanoid and AvatarPreviewUtils.needsClusterComposition(v3, humanoidDescriptionsByRigType[rigType]) then
				if callback then
					callback()
				end
				runAndWaitForClusterComposition(humanoid.ClusterCompositionFinished, present, nil, function()
					return model:FindFirstChildWhichIsA("WrapLayer", true) ~= nil
				end)
			else
				present() -- inferred equivalent call
			end
		end)
		if not success then
			if not flag2 and not flag then
				model.Parent = nil
				for _, model2 in models do
					model2.Parent = parent
				end
			end
			error(result, 0)
		end
		humanoidDescriptionsByRigType[rigType] = humanoidDescription

		if flag then
			return nil
		end
		return model
	end

	local function destroy()
		flag = true
		for _, model in modelsByRigType do
			model:Destroy()
		end
		table.clear(modelsByRigType)
		table.clear(humanoidDescriptionsByRigType)
	end

	return {
		build = build,
		destroy = destroy,
	}
end

return createAvatarModelPool