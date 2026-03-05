import json
import os

def get_config_commands_from_folder(folder_path):
    configs = {}
    for filename in os.listdir(folder_path):
        if filename.endswith(".json"):
            filepath = os.path.join(folder_path, filename)
            try:
                with open(filepath) as f:
                    data = json.load(f)
                response_content = data["response"]["choices"][0]["message"]["content"]
                
                # Remove markdown code blocks if present
                if "```json" in response_content:
                    # Extract JSON from markdown code block
                    start = response_content.find("```json") + 7
                    end = response_content.rfind("```")
                    response_content = response_content[start:end].strip()
                elif "```" in response_content:
                    # Handle generic code blocks
                    start = response_content.find("```") + 3
                    end = response_content.rfind("```")
                    response_content = response_content[start:end].strip()
                
                response_json = json.loads(response_content)
                configs[filename] = response_json.get("commands", [])
            except Exception as e:
                print(f"Error processing {filename}: {e}")
    return configs

# Example usage:
folder = "new_config"
output_file = "set_commands.txt"

all_commands = get_config_commands_from_folder(folder)
with open(output_file, "w") as out_f:
    for fname, commands in all_commands.items():
        out_f.write(f"{fname}:\n")
        for cmd in commands:
            cmd_stripped = cmd.strip()
            cmd_upper = cmd_stripped.upper()
            # Filter only SET commands (no need for indexes)
            if cmd_upper.startswith("ALTER SYSTEM SET") or cmd_upper.startswith("SET"):
                # Add ALTER SYSTEM prefix only if it doesn't already have it
                if cmd_upper.startswith("ALTER SYSTEM"):
                    full_cmd = cmd_stripped
                else:
                    full_cmd = f"ALTER SYSTEM {cmd_stripped}"
                out_f.write(f"  {full_cmd}\n")
print(f"SET commands saved to {output_file}")