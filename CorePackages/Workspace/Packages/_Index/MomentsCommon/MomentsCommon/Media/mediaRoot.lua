local CoreGui = game:GetService("CoreGui")

local function getOrCreateFolder(parent, name: string): Instance? -- 2 equivalent calls inferred from this helper
	local folder = parent:FindFirstChild(name)
	if folder and folder:IsA("Folder") then
		return folder
	end

	local folder2 = Instance.new("Folder")
	folder2.Name = name
	folder2.Parent = parent
	return folder2
end

local function createMediaRoot(name: string, p)
	local folder = getOrCreateFolder(p or CoreGui, "MomentMedia") -- inferred equivalent call
	local folder2 = getOrCreateFolder(folder, name) -- inferred equivalent call
	local function dispose()
		folder2:Destroy()

		if #folder:GetChildren() == 0 then
			folder:Destroy()
		end
	end

	return {
		folder = folder2,
		dispose = dispose,
	}
end

return createMediaRoot