# MedVision AI

A professional **non-clinical demonstration** of a multi-tenant medical imaging SaaS. It uses fictional patient records and synthetic reference images. Never enter or upload real patient data. There is no clinical inference or clinical validation.

## Run

```sh
npm ci
npm run dev
npm run build
```

Next.js / React / TypeScript static export with Tailwind CSS and reusable local UI primitives. The site opens in the radiologist demo role; use the account menu to switch roles or sign out into the demo login. All state is in memory; reload resets the demo. Local files are decoded in the browser and are not sent to a backend.

## Architecture

- `app/page.tsx`: clinical, platform administration and patient role navigation with clinic-scoped demonstration filtering.
- `components/dashboard.tsx`, `patients.tsx`, `management.tsx`, `upload.tsx`: management and upload workflows.
- `lib/imaging.ts`: lazy local file preview adapter for PNG/JPEG, supported uncompressed grayscale single-frame DICOM (Cornerstone3D CPU rendering of normalized preview pixels, with canvas fallback) and supported NIfTI scalar volumes (up to 32 sampled voxel planes, no affine reorientation). Not a diagnostic viewer. Compressed DICOM, multiframe, patient-space reconstruction and calibrated window/level are unsupported; contrast and brightness are display controls only.
- `components/workspace.tsx`: structured simulated observations, review and report export. Uploaded studies never generate clinical observations. Synthetic reference views are independent illustrations, not a coherent volume.
- `components/brain-viewer.tsx`: lazily loaded Three.js GLB schematic reference (not anatomically validated nor patient-reconstructed), region highlighting, demonstration marker, WebGL fallback. `scripts/create-brain-model.mjs` regenerates the optimized reference model.
- `backend/app/main.py` / `backend/schema.sql`: reference FastAPI and PostgreSQL contracts with OIDC token validation and read-only tenant policies. Not hosted, configured, security-reviewed, or connected to the frontend. Real auth/RBAC must be implemented and verified at the backend. Client role switching is a demo, not a security control.

## Production integration milestones

1. Implement verified OIDC identity provisioning, server-managed tenant membership, secure sessions, least-privilege write policies, authorization tests, audit persistence, encryption and file storage with short-lived signed access.
2. Expand the lightweight Cornerstone3D core preview adapter to a full DICOM image loader and tools, calibrated DICOM window/level, volume reconstruction, validated orientation, image annotations and supported transfer syntaxes. Use a validated NIfTI volume loader. Preserve the distinction between PNG/JPG preview and complete study. The UI uses local reusable components; Shadcn/ui is a future UI-library integration.
3. Provision separate authorized inference service (PyTorch/MONAI), model registry, dataset governance, annotation provenance, de-identification, training and independent validation. No model is trained here. Require human review; expose confidence only when actually supplied by validated models.
4. Load patient-derived segmentation in common patient-space coordinates and align it with DICOM/NIfTI volume; validated anatomical mesh, segmentation, transforms, and error checks must replace schematic reference overlays.
5. Add real payments, staff invitations, production audit logs, and a clinical/regulatory review before use with real patient data.

No accuracy statistics are presented as real. All clinical workflows, billing and service statuses are illustrative only.
