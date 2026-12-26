local LibraryTypes = require(script.Parent.LibraryTypes)

local function getFolderPreview(data, items)
	if data.className ~= "Folder" then
		return nil
	end
	local list = {}
	for _, item in items do
		if item.folderId == data.id and item.kind == data.kind then
			if item.className ~= "Folder" then
				return item
			end
			table.insert(list, item)
		end
	end
	for _, item in list do
		local folderPreview = getFolderPreview(item, items)
		if folderPreview ~= nil then
			return folderPreview
		end
	end
	return nil
end

return getFolderPreview