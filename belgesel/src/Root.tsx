import { Composition } from "remotion";
import { Deneme } from "./Deneme";

export const Root: React.FC = () => (
  <Composition id="Deneme" component={Deneme} durationInFrames={180} fps={60} width={1920} height={1080} />
);
