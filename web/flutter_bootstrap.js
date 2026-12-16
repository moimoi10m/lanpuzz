{{flutter_js}}
{{flutter_build_config}}

// Use a new cache key for the app entry point on each public release.
for (const build of _flutter.buildConfig.builds) {
  if (build.mainJsPath) build.mainJsPath += '?release=2';
}
_flutter.loader.load();
