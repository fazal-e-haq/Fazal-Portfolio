{{flutter_js}}
{{flutter_build_config}}
_flutter.loader.load({
  onEntrypointLoaded: async (engineInitializer) => {
    const engine = await engineInitializer.initializeEngine({
      hostElement: document.getElementById('portfolio-app'),
    });
    await engine.runApp();
  },
});
