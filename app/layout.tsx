import type { Metadata } from 'next';
import './globals.css';
export const metadata: Metadata={title:'MedVision AI — Clinical Workspace',description:'Intelligent medical imaging. Clearer clinical insights. A simulated clinical workflow prototype.'};
export default function RootLayout({children}:{children:React.ReactNode}){return <html lang="en"><body>{children}</body></html>}
