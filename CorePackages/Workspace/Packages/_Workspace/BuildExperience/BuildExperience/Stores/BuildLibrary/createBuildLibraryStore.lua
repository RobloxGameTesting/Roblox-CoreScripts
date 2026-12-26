local BuildExperience = script:FindFirstAncestor("BuildExperience")
local Signals = require(BuildExperience.Parent.Signals)
local FFlagBuildExperienceLibraryPolish1204 = require(BuildExperience.Flags.FFlagBuildExperienceLibraryPolish1204)

local text = game:DefineFastString("BuildExperienceLibraryImageClasses", "Decal,Texture,ImageLabel,ImageButton")
local text2 = game:DefineFastString("BuildExperienceLibrarySoundClasses", "Sound")
local text3 = game:DefineFastString(
	"BuildExperienceLibraryRoots",
	"Workspace,ReplicatedStorage,ReplicatedFirst,Lighting,SoundService,StarterGui,StarterPack,StarterPlayer"
)

local attributeName = game:DefineFastString("BuildExperienceLibraryDescriptionAttribute", "SemanticDescription")

local byClassName = {
	Decal = "Texture",
	Texture = "Texture",
	ImageLabel = "Image",
	ImageButton = "Image",
	ParticleEmitter = "Texture",
	Beam = "Texture",
	Trail = "Texture",
}
local byClassName2 = {
	Sound = "SoundId",
	AudioPlayer = "Asset",
}
local byKind = {
	Model = 1,
	Image = 2,
	Sound = 3,
}
local set = { ["6372755229"] = true }

local function isSystemMedia(text: string): boolean -- 1 equivalent call inferred from this helper
	if string.sub(text, 1, 11) == "rbxasset://" then
		return true
	end
	local v = string.match(text, "^rbxassetid://(%d+)$") or string.match(text, "[?&][iI][dD]=(%d+)")
	return v ~= nil and set[v] == true
end

local function parseList(text: string)
	local list = {}
	for text4 in string.gmatch(text, "[^,]+") do
		local result = string.match(text4, "^%s*(.-)%s*$")
		if result ~= "" and not table.find(list, result) then
			table.insert(list, result)
		end
	end
	return list
end

local function createBuildLibraryStore(p)
	local v = p or game
	local list = parseList(text)
	local list2 = parseList(text2)
	local list3 = parseList(text3)
	local signal, fn = Signals.createSignal({})
	local object = setmetatable({}, { __mode = "k" })
	local count = 0
	local ancestor
	local function getId(key) -- 2 equivalent calls inferred from this helper
		if object[key] == nil then
			count += 1
			object[key] = `Instance:{count}`
		end
		return object[key]
	end

	local dict = {}

	local function sameItems(list, list4): boolean
		if #list ~= #list4 then
			return false
		end
		for k, item in list4 do
			local item2 = list[k]
			for k2, v in item do
				if item2[k2] ~= v then
					return false
				end
			end
			for k2 in item2 do
				if item[k2] == nil then
					return false
				end
			end
		end
		return true
	end

	local function refresh()
		local list4 = {}
		local idSet = {}
		ancestor = nil
		local function parentFolderId(instance, result, rootName: string, kind: string): string?
			local parent = instance.Parent
			while parent ~= nil and parent ~= result do
				if parent.ClassName == "Folder" then
					local id = `{getId(parent)}:{kind}` -- inferred equivalent call
					if not idSet[id] then
						idSet[id] = true
						table.insert(list4, {
							id = id,
							instance = parent,
							displayName = parent.Name,
							path = parent:GetFullName(),
							className = "Folder",
							kind = kind,
							folderId = parentFolderId(parent, result, rootName, kind),
							rootName = rootName,
						})
					end
					return id
				end
				parent = parent.Parent
			end
			return nil
		end
		for _, serviceName in list3 do
			local success, result = pcall(function()
				return v:GetService(serviceName)
			end)
			if not success or result == nil then
				continue
			end
			if serviceName == "Workspace" then
				ancestor = result
			end
			local children = result:GetChildren()
			local i = 1
			while i <= #children do
				local instance = children[i]
				i += 1
				local className = instance.ClassName
				if className ~= "Model" then
					for _, child in instance:GetChildren() do
						table.insert(children, child)
					end
				end
				local v2 = if table.find(list, className) then byClassName[className] else nil
				local v3 = if table.find(list2, className) then byClassName2[className] else nil
				local kind

				if className == "Model" then
					kind = "Model"
				elseif v3 ~= nil then
					kind = "Sound"
					v2 = v3
				elseif v2 ~= nil then
					kind = "Image"
				else
					continue
				end

				local text = if v2 ~= nil then instance[v2] else nil
				if text == "" then
					continue
				end
				if FFlagBuildExperienceLibraryPolish1204 and text ~= nil and isSystemMedia(text) then -- inferred equivalent call
					continue
				end

				local attribute = instance:GetAttribute(attributeName)
				table.insert(list4, {
					id = getId(instance), -- inferred equivalent call
					instance = instance,
					displayName = instance.Name,
					path = instance:GetFullName(),
					className = className,
					kind = kind,
					folderId = parentFolderId(instance, result, serviceName, kind),
					rootName = serviceName,
					description = if type(attribute) == "string" and attribute ~= "" then attribute else nil,
					image = if kind == "Image" then text else nil,
					soundId = if kind == "Sound" then text else nil,
					model = if kind == "Model" then instance else nil,
				})
			end
		end
		local displayNames = {}
		for _, item in list4 do
			displayNames[item] = string.lower(item.displayName)
		end
		table.sort(list4, function(a, b): boolean
			if a.kind ~= b.kind then
				return byKind[a.kind] < byKind[b.kind]
			end
			local displayName, displayName2 = displayNames[a], displayNames[b]
			if displayName ~= displayName2 then
				return displayName < displayName2
			end
			if a.path ~= b.path then
				return a.path < b.path
			end
			return a.id < b.id
		end)
		if sameItems(signal(false), list4) then
			return
		end
		dict = {}
		for _, item in list4 do
			dict[item.id] = item
		end
		fn(list4)
	end

	local function getItem(p, key: string)
		signal(p)
		return dict[key]
	end

	local function resolveWorldItem(world)
		local instance = world
		while instance ~= nil do
			local entry = object[instance]
			local v = if entry ~= nil then dict[entry] else nil
			if v ~= nil and v.model == instance then
				return if ancestor ~= nil and instance:IsDescendantOf(ancestor) then v else nil
			end
			instance = instance.Parent
		end
		return nil
	end

	return {
		refresh = refresh,
		getItems = signal,
		getItem = getItem,
		resolveWorldItem = resolveWorldItem,
	}
end

return createBuildLibraryStore