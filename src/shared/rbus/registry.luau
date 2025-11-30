local property = require(script.Parent.property)
local types = require(script.Parent.types)

type maybe_nil<T> = types.maybe_nil<T>
type map<T, U> = types.map<T, U>
type rbus_interface = types.rbus_interface

local registry = {}

local interfaces = {}

local function split_dot_path(path: string): {string}
    local parts = {}
    for part in string.gmatch(path, "[^%.]+") do
        table.insert(parts,part)
    end
    return parts
end

local function set_interface(path: string,iface: rbus_interface): ()
    local parts = split_dot_path(path)

    local node = interfaces

    for i = 1, #parts - 1 do
        local part = parts[i]
        if node[part] == nil then
            node[part] = {}
        end
        node = node[part]
    end

    node[parts[#parts]] = iface
end

local function get_interface(path: string): maybe_nil<rbus_interface>
    local parts = split_dot_path(path)
    local node = interfaces

    for i = 1, #parts do
        node = node[parts[i]]
        if node == nil then
            return nil
        end
    end

    return node
end

local function flatten_path(node: any, prefix: string): (string, any)
    prefix = prefix or ""

    -- Stop flattening if this is an interface (it's the final node we are looking for)
    if type(node) == "table" and node.name ~= nil then
        return prefix, node
    end

    local keys = {}
    for k in pairs(node) do
        table.insert(keys, k)
    end

    -- If there is exactly one child, AND that child is a namespace, recurse to flatten.
    if #keys == 1 then
        local key = keys[1]
        local child = node[key]

        -- Only continue if the child is a namespace (a table without a .name property)
        if type(child) == "table" and child.name == nil then
            -- Child is another namespace: flatten recursively
            local new_prefix = prefix == "" and key or (prefix .. "." .. key)
            return flatten_path(child, new_prefix)
        else
            -- The only child is either an interface (node.name ~= nil) or a non-table.
            -- STOP HERE, and return the current prefix and the entire current node.
            return prefix, node
        end
    else
        -- Multiple or no children: stop flattening
        return prefix, node
    end
end

local function print_interface(iface: rbus_interface, indent: number) : string
    indent = indent or 0
    local pad = string.rep(" ", indent)
    local lines = {}

    if iface.methods then
        for name, _ in pairs(iface.methods) do
            table.insert(lines,pad .. "  " .. name .. " (method)")
        end
    end

    if iface.properties then
        for name, _ in pairs(iface.properties) do
            table.insert(lines,pad .. "  " .. name .. " (property)")
        end
    end

    if iface.signals then
        for name, _ in pairs(iface.signals) do
            table.insert(lines,pad .. "  " .. name .. " (signal)")
        end
    end
    

    return table.concat(lines,"\n")
end

local function pretty(node: any, indent: number): string
    indent = indent or 0
    local pad = string.rep(" ", indent)
    local out = {}

    for key, value in pairs(node) do
        
        if type(value) == "table" then
            
            local flat_key, flat_node = flatten_path(value, key)

            if flat_key ~= key and flat_key ~= "" then
                table.insert(out,pad .. flat_key .. ".")
                table.insert(out,pretty(flat_node, indent + 2))
            
            else
                if type(value) == "table" and value.name ~= nil then
                    table.insert(out,pad .. key .. " (interface)")
                    table.insert(out,print_interface(value, indent))
                else
                    table.insert(out,pad .. key .. ".")
                    table.insert(out,pretty(value, indent + 2))
                end
            end
            
        else
            -- Not a table.
            table.insert(out,pad .. key .. " = " .. tostring(value))
        end
    end

    return table.concat(out,"\n")
end

function registry.register(iface: rbus_interface): ()
    set_interface(iface.name, iface)
end

function registry.get(name: string): maybe_nil<rbus_interface>
    return get_interface(name)
end

function registry.get_all(): map<string,rbus_interface>
    return interfaces
end

function registry.pretty_print()
    print('\n'..pretty(interfaces, 0))
end

return registry
