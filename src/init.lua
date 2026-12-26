local path = {}

path.separator = string.sub(package.config, 1, 1)

local isWindows = path.separator == "\\"

-- Windows takes both slashes everywhere. Elsewhere a backslash is a letter like any other, which a
-- file name may have.
local slash = isWindows and "[/\\]" or "/"
local notSlash = isWindows and "[^/\\]" or "[^/]"

---@param p string
---@return string
function path.basename(p)
	return string.match(p, "(" .. notSlash .. "+)$") or ""
end

---@param p string
---@return string
function path.extension(p)
	local base = path.basename(p)
	if base:sub(1, 1) == "." and not base:find(".", 2, true) then
		return ""
	end
	return base:match("%.([^%.]+)$") or ""
end

---@param p string
---@return string
function path.dirname(p)
	local dir = p:match("^(.*)" .. slash)
	if dir == "" then return "/" end
	return dir or "."
end

local windowsDriveLetter = "^%a:[/\\]"

---@param p string
---@return boolean?
function path.isAbsolute(p)
	local first = string.sub(p, 1, 1)
	if first == "/" then
		return true
	end

	if isWindows then
		return first == "\\" or string.match(p, windowsDriveLetter) ~= nil
	end
end

---@param p string
---@return fun(): string?
function path.parts(p)
	return string.gmatch(p, notSlash .. "+")
end

---@param p string
---@return string?
function path.root(p)
	local root = string.sub(p, 1, 1)
	if root == "/" or root == path.separator then
		return path.separator
	end

	if isWindows then
		root = string.match(p, windowsDriveLetter)
		if root then
			return root
		end
	end
end

---@param p string
---@return string
function path.normalize(p)
	local root = path.root(p) -- Root if absolute
	local isRelative = root == nil
	local parts = {}

	for part in path.parts(p) do
		if part == ".." then
			if #parts > 0 and parts[#parts] ~= ".." then
				table.remove(parts)
			elseif isRelative then
				parts[#parts + 1] = ".."
			end
		elseif part ~= "." and part ~= "" then
			parts[#parts + 1] = part
		end
	end

	if #parts == 0 then
		return root or "."
	else
		local result = table.concat(parts, path.separator)
		if root and root == path.separator then
			return root .. result
		else
			return result
		end
	end
end

---@param base string
---@param relative string
---@return string
function path.resolve(base, relative)
	if path.isAbsolute(relative) then
		return path.normalize(relative)
	end

	return path.normalize(base .. path.separator .. relative)
end

---@param ... string
---@return string
function path.join(...)
	return table.concat({ ... }, path.separator)
end

---@param from string
---@param to string
---@return string
function path.relative(from, to)
	from = path.normalize(from)
	to = path.normalize(to)

	local fromParts = {}
	for part in path.parts(from) do fromParts[#fromParts + 1] = part end

	local toParts = {}
	for part in path.parts(to) do toParts[#toParts + 1] = part end

	local commonLength = 0
	for i = 1, math.min(#fromParts, #toParts) do
		if fromParts[i] == toParts[i] then
			commonLength = i
		else
			break
		end
	end

	local relativeParts = {}
	for _ = commonLength + 1, #fromParts do relativeParts[#relativeParts + 1] = ".." end
	for i = commonLength + 1, #toParts do relativeParts[#relativeParts + 1] = toParts[i] end

	if #relativeParts == 0 then
		return "."
	end

	return table.concat(relativeParts, path.separator)
end

return path
