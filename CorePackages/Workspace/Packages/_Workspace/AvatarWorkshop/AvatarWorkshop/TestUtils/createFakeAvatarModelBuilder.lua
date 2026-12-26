local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")

local AvatarModelBuilder = require(AvatarWorkshop.Components.AvatarPreview.AvatarModelBuilder)

local function createFakeAvatarModelBuilder()
	local fakeAvatarModelBuilder

	local function syncWrapLayer(parent, description)
		local fakeLayeredClothing = parent:FindFirstChild("FakeLayeredClothing")
		if fakeLayeredClothing then
			fakeLayeredClothing:Destroy()
		end
		if #description:GetAccessories(false) > 0 and fakeAvatarModelBuilder.wrapsLayeredAccessories then
			local fakeLayeredClothing2 = Instance.new("MeshPart")
			fakeLayeredClothing2.Name = "FakeLayeredClothing"
			Instance.new("WrapLayer").Parent = fakeLayeredClothing2
			fakeLayeredClothing2.Parent = parent
		end
	end

	fakeAvatarModelBuilder = {
		createdModels = {},
		createdDescriptions = {},
		appliedDescriptions = {},
		wrapsLayeredAccessories = true,
		applyDefaultClothing = function(p)
			return p
		end,
		createModel = function(createdDescription, p)
			local model = Instance.new("Model")
			model.Name = p.Name

			local humanoidRootPart = Instance.new("Part")
			humanoidRootPart.Name = "HumanoidRootPart"
			humanoidRootPart.Size = Vector3.new(2, 2, 1)
			humanoidRootPart.Parent = model

			Instance.new("Humanoid").Parent = model
			syncWrapLayer(model, createdDescription)

			table.insert(fakeAvatarModelBuilder.createdModels, model)
			table.insert(fakeAvatarModelBuilder.createdDescriptions, createdDescription)
			return model
		end,
		applyDescription = function(p, appliedDescription)
			table.insert(fakeAvatarModelBuilder.appliedDescriptions, appliedDescription)
			local parent = p.Parent
			if parent and parent:IsA("Model") then
				syncWrapLayer(parent, appliedDescription)
			end
		end,
	}
	return fakeAvatarModelBuilder
end

return createFakeAvatarModelBuilder