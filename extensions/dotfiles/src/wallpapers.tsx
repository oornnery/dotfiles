// Wallpapers (Super+Ctrl+W): the images, GIFs and videos in ~/Pictures/Wallpapers
// as a grid, one section per subfolder. Enter sets one with the `wallpaper`
// script; videos show a frame that the script makes once and keeps in ~/.cache.
import { Action, ActionPanel, Grid, Icon, closeMainWindow, showToast, Toast } from "@vicinae/api";
import { execFile, execFileSync } from "node:child_process";
import { readdirSync, statSync } from "node:fs";
import { basename, dirname, join, relative } from "node:path";
import { useEffect, useState } from "react";
import { wallpapers as root } from "./paths";

const images = /\.(jpe?g|png|webp|gif)$/i;
const videos = /\.(mp4|webm|mkv|mov|avi)$/i;

function walk(dir: string): string[] {
	let entries: string[];
	try {
		entries = readdirSync(dir);
	} catch {
		return [];
	}
	return entries.flatMap((name) => {
		const path = join(dir, name);
		try {
			if (statSync(path).isDirectory()) return walk(path);
		} catch {
			return [];
		}
		return images.test(name) || videos.test(name) ? [path] : [];
	});
}

function current(): string {
	try {
		return execFileSync("wallpaper", ["current"], { encoding: "utf8" }).trim();
	} catch {
		return "";
	}
}

function run(args: string[]): Promise<void> {
	return new Promise((resolve, reject) =>
		execFile("wallpaper", args, (error, _out, stderr) => (error ? reject(new Error(stderr || error.message)) : resolve())),
	);
}

export default function Wallpapers() {
	const [files] = useState(() => walk(root).sort());
	const [now] = useState(current);
	const [thumbs, setThumbs] = useState<Record<string, string>>({});

	// One video frame at a time, so a folder of videos does not start many ffmpegs.
	useEffect(() => {
		let stop = false;
		(async () => {
			for (const file of files.filter((f) => videos.test(f))) {
				if (stop) return;
				const thumb = await new Promise<string>((resolve) =>
					execFile("wallpaper", ["thumb", file], (error, out) => resolve(error ? "" : out.trim())),
				);
				if (thumb) setThumbs((t) => ({ ...t, [file]: thumb }));
			}
		})();
		return () => {
			stop = true;
		};
	}, [files]);

	const set = async (args: string[]) => {
		try {
			await run(args);
			await closeMainWindow();
		} catch (error) {
			await showToast({ style: Toast.Style.Failure, title: "wallpaper failed", message: String(error) });
		}
	};

	const groups = [...new Set(files.map((f) => relative(root, dirname(f)) || "Wallpapers"))];
	if (files.length === 0) {
		return (
			<Grid>
				<Grid.EmptyView
					icon={Icon.Image}
					title="No wallpapers yet"
					description={`Put images, GIFs or videos in ${root}; a subfolder named after a theme goes with that theme.`}
				/>
			</Grid>
		);
	}
	return (
		<Grid columns={3} aspectRatio="16/9" fit={Grid.Fit.Fill} searchBarPlaceholder="Search the wallpapers...">
			{groups.map((group) => (
				<Grid.Section key={group} title={group}>
					{files
						.filter((f) => (relative(root, dirname(f)) || "Wallpapers") === group)
						.map((file) => {
							const video = videos.test(file);
							return (
								<Grid.Item
									key={file}
									title={basename(file)}
									keywords={[group, video ? "video" : file.toLowerCase().endsWith(".gif") ? "gif" : "image"]}
									content={video ? (thumbs[file] ?? Icon.Video) : file}
									accessory={
										file === now
											? { icon: Icon.CheckCircle, tooltip: "Set now" }
											: video
												? { icon: Icon.Video, tooltip: "Video" }
												: undefined
									}
									actions={
										<ActionPanel>
											<Action title="Set as Wallpaper" icon={Icon.Image} onAction={() => set([file])} />
											<Action
												title="Random From This Folder"
												icon={Icon.Shuffle}
												onAction={() => set(["random", dirname(file)])}
											/>
											<Action.ShowInFinder path={file} title="Show in the File Manager" />
											<Action.CopyToClipboard title="Copy the Path" content={file} />
										</ActionPanel>
									}
								/>
							);
						})}
				</Grid.Section>
			))}
		</Grid>
	);
}
