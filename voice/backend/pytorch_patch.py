"""
PyTorch 2.6+ Compatibility Patch for TTS
This module patches torch.load to handle weights_only compatibility issues
Import this before importing TTS modules
"""

import torch

# Store original torch.load function
_original_torch_load = torch.load

def patched_torch_load(*args, **kwargs):
    """
    Patched version of torch.load that defaults weights_only to False
    for backward compatibility with TTS models
    """
    if 'weights_only' not in kwargs:
        kwargs['weights_only'] = False
    return _original_torch_load(*args, **kwargs)

# Apply the patch
torch.load = patched_torch_load

# Also add safe globals for TTS classes
try:
    import torch.serialization

    # TTS classes that should be safe to load
    safe_class_names = [
        'TTS.tts.configs.xtts_config.XttsConfig',
        'TTS.tts.configs.shared_configs.BaseDatasetConfig',
        'TTS.tts.configs.shared_configs.BaseAudioConfig',
        'TTS.tts.configs.shared_configs.BaseTrainingConfig',
        'TTS.vocoder.configs.hifigan_config.HifiganConfig',
        'TTS.vocoder.configs.shared_configs.BaseVocoderConfig'
    ]

    safe_classes = []
    for class_name in safe_class_names:
        try:
            module_path, class_name = class_name.rsplit('.', 1)
            module = __import__(module_path, fromlist=[class_name])
            safe_classes.append(getattr(module, class_name))
        except (ImportError, AttributeError):
            pass  # Class not available, skip

    if safe_classes:
        torch.serialization.add_safe_globals(safe_classes)

except (ImportError, AttributeError):
    pass  # PyTorch version doesn't support safe globals

print("✅ PyTorch compatibility patch applied for TTS")