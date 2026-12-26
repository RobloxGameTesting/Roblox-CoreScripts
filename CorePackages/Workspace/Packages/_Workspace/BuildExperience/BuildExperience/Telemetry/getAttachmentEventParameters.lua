local BuildExperience = script:FindFirstAncestor("BuildExperience")

local chatTypes = require(BuildExperience.Chat.chatTypes)
local pastedTextAttachment = require(BuildExperience.Chat.pastedTextAttachment)
local pickedTextFileAttachment = require(BuildExperience.Chat.pickedTextFileAttachment)
local getImageAttachmentKind = require(BuildExperience.Chat.getImageAttachmentKind)
local getResourceAttachmentKind = require(BuildExperience.Chat.getResourceAttachmentKind)
local isUnknownMimeType = require(BuildExperience.FilePicker.isUnknownMimeType)
local getUtf16Length = require(BuildExperience.utils.getUtf16Length)

local list = table.freeze({
	"txt",
	"text",
	"md",
	"markdown",
	"mdx",
	"rst",
	"adoc",
	"org",
	"tex",
	"log",
	"rtf",
	"pdf",
	"doc",
	"docx",
	"odt",
	"pages",
	"csv",
	"tsv",
	"xls",
	"xlsx",
	"ods",
	"numbers",
	"ppt",
	"pptx",
	"odp",
	"key",

	"json",
	"jsonc",
	"json5",
	"ndjson",
	"jsonl",
	"yaml",
	"yml",
	"toml",
	"ini",
	"cfg",
	"conf",
	"config",
	"env",
	"properties",
	"plist",
	"xml",
	"xsd",
	"xsl",
	"proto",
	"graphql",
	"gql",
	"sql",
	"lock",

	"html",
	"htm",
	"xhtml",
	"css",
	"scss",
	"sass",
	"less",
	"styl",
	"vue",
	"svelte",
	"astro",

	"lua",
	"luau",
	"ts",
	"tsx",
	"mts",
	"cts",
	"js",
	"jsx",
	"mjs",
	"cjs",
	"py",
	"pyi",
	"ipynb",
	"rb",
	"go",
	"rs",
	"java",
	"kt",
	"kts",
	"scala",
	"groovy",
	"gradle",
	"swift",
	"m",
	"mm",
	"c",
	"h",
	"cc",
	"cpp",
	"cxx",
	"hh",
	"hpp",
	"hxx",
	"inl",
	"cs",
	"fs",
	"vb",
	"php",
	"pl",
	"pm",
	"r",
	"jl",
	"dart",
	"ex",
	"exs",
	"erl",
	"hrl",
	"hs",
	"ml",
	"mli",
	"clj",
	"cljs",
	"edn",
	"lisp",
	"el",
	"scm",
	"rkt",
	"zig",
	"nim",
	"v",
	"sv",
	"vhd",
	"asm",
	"s",
	"wat",
	"glsl",
	"hlsl",
	"shader",
	"sh",
	"bash",
	"zsh",
	"fish",
	"ps1",
	"psm1",
	"bat",
	"cmd",
	"vim",
	"cmake",
	"mk",
	"make",
	"dockerfile",
	"tf",
	"hcl",
	"nix",
	"bzl",
	"patch",
	"diff",

	"rbxm",
	"rbxmx",
	"rbxl",
	"rbxlx",

	"png",
	"jpg",
	"jpeg",
	"jfif",
	"webp",
	"gif",
	"bmp",
	"tga",
	"tif",
	"tiff",
	"heic",
	"heif",
	"avif",
	"ico",
	"svg",
	"psd",

	"mp3",
	"wav",
	"ogg",
	"flac",
	"m4a",
	"aac",
	"mp4",
	"mov",
	"m4v",
	"webm",
	"avi",
	"mkv",
	"fbx",
	"obj",
	"gltf",
	"glb",
	"stl",
	"blend",

	"zip",
	"gz",
	"tgz",
	"tar",
	"rar",
	"7z",
})

local function getExtension(name: string) -- 2 equivalent calls inferred from this helper
	local text = string.match(name, "%.(%w+)$")
	if text == nil then
		return nil
	end
	text = string.lower(text)
	return if table.find(list, text) then text else nil
end

local function forImage(p)
	return { kind = getImageAttachmentKind(p), attachmentId = p.id or p.attachmentId }
end

local function forResource(data)
	local resourceAttachmentKind = getResourceAttachmentKind(data)
	if data.type == "resource_link" then
		return { kind = resourceAttachmentKind, mimeType = data.mimeType }
	end
	local pastedText = pastedTextAttachment.getPastedText(data)
	if pastedText ~= nil then
		return {
			kind = resourceAttachmentKind,
			attachmentId = pastedTextAttachment.getId(data),
			mimeType = data.resource.mimeType,
			sizeUtf16 = tostring(getUtf16Length(pastedText)),
		}
	end

	local fileName = pickedTextFileAttachment.getFileName(data)
	if fileName ~= nil then
		return {
			kind = resourceAttachmentKind,
			attachmentId = pickedTextFileAttachment.getId(data),
			extension = getExtension(fileName), -- inferred equivalent call
			mimeType = data.resource.mimeType,
		}
	end
	return { kind = resourceAttachmentKind, mimeType = data.resource.mimeType }
end

local function forPickedFile(path)
	local mimeType = path:GetMimeType()
	return {
		mimeType = if isUnknownMimeType(mimeType) then nil else mimeType,
		extension = getExtension(path:GetName()), -- inferred equivalent call
	}
end

local function withPickedFile(path, object)
	local clone = table.clone(path)
	for k, v in forPickedFile(object) do
		if clone[k] == nil then
			clone[k] = v
		end
	end
	return clone
end

local function forPrompt(options)
	local counts = {}
	local images = options.images or {}
	local resourceAttachments = options.resourceAttachments or {}
	for _, image in images do
		local imageAttachmentKind = getImageAttachmentKind(image)
		counts[imageAttachmentKind] = (counts[imageAttachmentKind] or 0) + 1
	end
	for _, resourceAttachment in resourceAttachments do
		local resourceAttachmentKind = getResourceAttachmentKind(resourceAttachment)
		counts[resourceAttachmentKind] = (counts[resourceAttachmentKind] or 0) + 1
	end
	return {
		captureCount = tostring(counts.Capture or 0),
		photoCount = tostring(counts.Photo or 0),
		fileCount = tostring(counts.File or 0),
		pastedTextCount = tostring(counts.PastedText or 0),
		attachmentCount = tostring(#images + #resourceAttachments),
	}
end

return {
	forImage = forImage,
	forResource = forResource,
	forPickedFile = forPickedFile,
	withPickedFile = withPickedFile,
	forPrompt = forPrompt,
}