local InGameAssetReporting = script:FindFirstAncestor("InGameAssetReporting")
local Types = require(InGameAssetReporting.Analysis.Types)

function extractAssetIdsFromInstance(instance)
	local v = {
		Package = {},
		Model = {},
		Image = {},
		Mesh = {},
		Text = {},
		Video = {},
	}
	if instance:IsA("PackageLink") and instance.PackageId ~= "" and instance.VersionNumber > 0 then
		table.insert(v.Package, {
			id = instance.PackageId,
			version = instance.VersionNumber,
		})
	elseif instance:IsA("Model") and instance.SourceAssetId > 0 then
		table.insert(v.Model, tostring(instance.SourceAssetId))
	elseif instance:IsA("MeshPart") and instance.MeshId ~= "" then
		table.insert(v.Mesh, instance.MeshId)
		if instance.TextureID ~= "" then
			table.insert(v.Image, instance.TextureID)
		end
	elseif
		(
			instance.ClassName == "FileMesh"
			or instance.ClassName == "SpecialMesh" and instance.MeshType == Enum.MeshType.FileMesh
		)
		and instance.MeshId ~= ""
	then
		table.insert(v.Mesh, instance.MeshId)
		if instance.TextureId ~= "" then
			table.insert(v.Image, instance.TextureId)
		end
	elseif instance:IsA("ImageLabel") and instance.Image ~= "" then
		table.insert(v.Image, instance.Image)
	elseif instance:IsA("ImageButton") then
		if instance.Image ~= "" then
			table.insert(v.Image, instance.Image)
		end
		if instance.HoverImage ~= "" then
			table.insert(v.Image, instance.HoverImage)
		end
		if instance.PressedImage ~= "" then
			table.insert(v.Image, instance.PressedImage)
		end
	elseif instance:IsA("Decal") and instance.Texture ~= "" then
		table.insert(v.Image, instance.Texture)
	elseif instance:IsA("SurfaceAppearance") and instance.ColorMap ~= "" then
		table.insert(v.Image, instance.ColorMap)
	elseif
		instance:IsA("TextLabel")
		and instance.Text ~= ""
		and game:GetEngineFeature("ExperienceStateCaptureExperienceChatSupport")
		or instance:IsA("TextButton")
			and instance.Text ~= ""
			and game:GetEngineFeature("ExperienceStateCaptureExperienceChatSupport")
	then
		table.insert(v.Text, instance.Text)
	elseif instance:IsA("TextBox") and game:GetEngineFeature("ExperienceStateCaptureExperienceChatSupport") then
		if instance.Text ~= "" then
			table.insert(v.Text, instance.Text)
		elseif instance.PlaceholderText ~= "" then
			table.insert(v.Text, instance.PlaceholderText)
		end
	elseif instance:IsA("VideoFrame") then
		if instance.Video ~= "" then
			table.insert(v.Video, instance.Video)
		end
	else
		return nil
	end

	return v
end

return extractAssetIdsFromInstance