// Where the extension reads from. The repo is ~/dotfiles unless $DOTFILES says
// otherwise (in the environment Vicinae starts with).
import { homedir } from "node:os";
import { join } from "node:path";

export const repo = process.env.DOTFILES ?? join(homedir(), "dotfiles");
export const docs = join(repo, "docs");
export const snippets = join(homedir(), ".config", "pet", "snippet.toml");
export const wallpapers = process.env.WALLPAPERS ?? join(homedir(), "Pictures", "Wallpapers");
