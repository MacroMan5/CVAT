# CVAT + Nuclio Setup

Self-hosted [CVAT](https://github.com/cvat-ai/cvat) with Nuclio serverless auto-annotation, pre-configured for the [autotrain-yolo](https://github.com/MacroMan5/autotrain-yolo) active learning pipeline.

This is **not a fork** — it's a lightweight overlay on the official CVAT repository. The setup scripts clone official CVAT and apply the minimal configuration needed for serverless auto-annotation.

## What This Adds

| Component | Purpose |
|---|---|
| `docker-compose.override.yml` | Enables Nuclio serverless platform for auto-annotation |
| `nuclio-dashboard.Dockerfile` | Fixes Docker CLI compatibility with Docker Desktop 29+ |
| `setup` script | One-command clone + configure |
| `launch-cvat` script | One-command start with health checks |

## Quick Start

### Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (running)
- [Git](https://git-scm.com/)
- ~10 GB disk space (CVAT images)

### Windows

```cmd
git clone https://github.com/MacroMan5/CVAT.git
cd CVAT
setup.bat
launch-cvat.bat
```

### Linux / macOS

```bash
git clone https://github.com/MacroMan5/CVAT.git
cd CVAT
chmod +x setup.sh launch-cvat.sh
./setup.sh
./launch-cvat.sh
```

## Services

| Service | URL | Purpose |
|---|---|---|
| CVAT | http://localhost:8080 | Annotation platform |
| Nuclio | http://localhost:8070 | Serverless function dashboard |
| Grafana | http://localhost:3000 | Analytics and monitoring |

## First-Time Setup

After CVAT starts, create a superuser account:

```bash
cd cvat
docker compose exec cvat_server bash -ic 'python3 manage.py createsuperuser'
```

## Using with autotrain-yolo

### 1. Create a Personal Access Token

1. Log in to CVAT at http://localhost:8080
2. Go to **Settings** > **Personal Access Tokens**
3. Create a token and set the environment variable:

```bash
export CVAT_ACCESS_TOKEN="your-token-here"
```

### 2. Configure your project

Add a `cvat:` section to your `yolo-project.yaml`:

```yaml
cvat:
  url: http://localhost:8080
  project_id: 1
```

### 3. Active Learning Loop

```
Annotate in CVAT
    ↓
yolo-cvat pull              → download annotations as YOLO dataset
    ↓
yolo-train / /experiment    → train a model
    ↓
yolo-analyze                → find uncertain predictions
    ↓
yolo-cvat push              → send uncertain images back to CVAT
    ↓
yolo-cvat deploy --model best.pt  → deploy model for auto-annotation
    ↓
Repeat
```

### 4. Deploy a Model for Auto-Annotation

Package a trained YOLO model as a Nuclio function so CVAT can use it for automatic annotation:

```bash
yolo-cvat deploy --model best.pt
```

This creates a serverless function that appears in CVAT under **Actions > Automatic annotation**.

## Dataset Converter

Need to import an existing YOLO dataset into CVAT? Use [dataset-converter](https://github.com/MacroMan5/dataset-converter) to convert between formats:

```bash
pip install dataset-converter

# Convert YOLO dataset to CVAT import format
dataset-converter --cli -i path/to/dataset -f cvat

# With explicit class names
dataset-converter --cli -i path/to/dataset -f cvat -c dog cat bird

# Convert to Roboflow format
dataset-converter --cli -i path/to/dataset -f roboflow -c head player
```

Supports YOLO → CVAT (Darknet YOLO 1.1), Roboflow, and YOLO train/val split formats. Also has a GUI mode — just run `dataset-converter` with no arguments.

## Built-in AI Models

CVAT ships with auto-annotation functions in its `ai-models/` directory (part of the official repo):

- **Ultralytics YOLO** — detection, segmentation, classification, OBB, pose
- **Hugging Face Transformers** — detection, segmentation, classification
- **SAM2 Tracker** — mask/polygon tracking across video frames

See [CVAT auto-annotation docs](https://docs.cvat.ai/docs/api_sdk/sdk/auto-annotation/) for usage.

## Updating CVAT

To update to a newer CVAT version:

```bash
cd cvat
git pull origin develop
cd ..
# Re-apply overlay (setup script is safe to re-run)
setup.bat   # or ./setup.sh
```

## Related Repos

| Repo | Purpose |
|---|---|
| [autotrain-yolo](https://github.com/MacroMan5/autotrain-yolo) | Autonomous YOLO training pipeline with experiment engine |
| [dataset-converter](https://github.com/MacroMan5/dataset-converter) | Convert YOLO datasets for CVAT/Roboflow import |
