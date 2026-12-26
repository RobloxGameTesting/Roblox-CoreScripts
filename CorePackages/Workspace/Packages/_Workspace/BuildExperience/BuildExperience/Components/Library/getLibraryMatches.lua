local BuildExperience = script:FindFirstAncestor("BuildExperience")
local createBuildLibraryStore = require(BuildExperience.Stores.BuildLibrary.createBuildLibraryStore)

local function getLibraryMatches(libraryMatches, kind, text: string, folderId: string?, flag: boolean)
	local libraryMatches2 = {}
	local pattern = string.lower(text)
	local folderIdsById = {}
	if flag and folderId ~= nil then
		for _, libraryMatch in libraryMatches do
			if libraryMatch.className == "Folder" and libraryMatch.folderId ~= nil then
				folderIdsById[libraryMatch.id] = libraryMatch.folderId
			end
		end
	end
	for _, libraryMatch in libraryMatches do
		local flag2 = libraryMatch.folderId == folderId
		if flag then
			local folderId2 = libraryMatch.folderId
			while folderId ~= nil and folderId2 ~= nil and folderId2 ~= folderId do
				folderId2 = folderIdsById[folderId2]
			end
			flag2 = libraryMatch.className ~= "Folder" and (folderId == nil or folderId2 == folderId)
		end
		if
			(kind == nil or libraryMatch.kind == kind)
			and flag2
			and (pattern == "" or string.find(string.lower(libraryMatch.displayName), pattern, 1, true) ~= nil)
		then
			table.insert(libraryMatches2, libraryMatch)
		end
	end
	return libraryMatches2
end

return getLibraryMatches