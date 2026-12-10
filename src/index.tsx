/* eslint-disable react-native/no-inline-styles */
import {
  requireNativeComponent,
  UIManager,
  Platform,
  type ViewStyle,
  findNodeHandle,
  type NativeSyntheticEvent,
  LayoutAnimation,
  View,
} from 'react-native';
import type { Config } from './models';
import {
  useImperativeHandle,
  type Ref,
  forwardRef,
  useRef,
  useCallback,
  type MutableRefObject,
  useState,
  useMemo,
} from 'react';

export * from './models';

const LINKING_ERROR =
  `The package 'card-react-native' doesn't seem to be linked. Make sure: \n\n` +
  Platform.select({ ios: "- You have run 'pod install'\n", default: '' }) +
  '- You rebuilt the app after installing the package\n' +
  '- You are not using Expo Go\n';

const ComponentName = 'CardSdkReactNativeView';

export const CardSdkReactNativeView =
  UIManager.getViewManagerConfig(ComponentName) != null
    ? requireNativeComponent<ITapCardViewNativeProps>(ComponentName)
    : () => {
        throw new Error(LINKING_ERROR);
      };

export interface ITapCardViewInputRef {
  generateToken: () => void;
}

export type TapCardViewInputRef = Ref<ITapCardViewInputRef>;
export interface ITapCardViewProps {
  style: ViewStyle;
  config: Config;
  onSuccess: (token: Object) => void;
  onReady: () => void;
  onFocus: () => void;
  onHeightChange: (height: number) => void;
  onBinIdentification: (binIdentification: Object) => void;
  onInvalidInput: (invalid: boolean) => void;
  onError: (error: object) => void;
  onChangeSaveCard: (saveCard: boolean) => void;
  /** The payer backed out, ex closed the 3ds page. The card form keeps what was typed. iOS only for now */
  onCanceled?: () => void;
  /** The payer tapped the scan card button. The sdk opens the scanner itself. iOS only for now */
  onScannerClick?: () => void;
  /** A 3ds page is about to open, with its details as a json string. The sdk shows it itself. iOS only for now */
  onThreeDSRedirect?: (data: string) => void;
}

export interface ITapCardViewNativeProps {
  style: ViewStyle;
  config: Config;
  ref: TapCardViewInputRef;
  onSuccess: ({
    nativeEvent: { data },
  }: NativeSyntheticEvent<{ data: Object }>) => void;
  onReadyCallback: () => void;
  onFocusCallback: () => void;
  onHeightChange: ({
    nativeEvent: { data },
  }: NativeSyntheticEvent<{ data: number }>) => void;
  onBinIdentification: ({
    nativeEvent: { data },
  }: NativeSyntheticEvent<{ data: Object }>) => void;
  onInvalidInput: ({
    nativeEvent: { data },
  }: NativeSyntheticEvent<{ data: boolean }>) => void;
  onError: ({
    nativeEvent: { data },
  }: NativeSyntheticEvent<{ data: Object }>) => void;
  onChangeSaveCard: ({
    nativeEvent: { data },
  }: NativeSyntheticEvent<{ data: boolean }>) => void;
  onCanceledCallback: () => void;
  onScannerClickCallback: () => void;
  onThreeDSRedirect: ({
    nativeEvent: { data },
  }: NativeSyntheticEvent<{ data: string }>) => void;
}

// UIManager.setLayoutAnimationEnabledExperimental &&
//   UIManager.setLayoutAnimationEnabledExperimental(true);

function TapCardView(
  {
    style,
    config,
    onSuccess,
    onReady,
    onFocus,
    onHeightChange,
    onBinIdentification,
    onInvalidInput,
    onError,
    onChangeSaveCard,
    onCanceled,
    onScannerClick,
    onThreeDSRedirect,
  }: ITapCardViewProps,
  ref: TapCardViewInputRef
) {
  const viewRef =
    useRef<ITapCardViewInputRef>() as MutableRefObject<ITapCardViewInputRef>;
  const [height, setHeight] = useState(style.height ?? 90.5);
  const [addFlex, setAddFlex] = useState(false);

  const generateToken = useCallback(() => {
    return UIManager.dispatchViewManagerCommand(
      // @ts-ignore
      findNodeHandle(viewRef.current),
      // @ts-ignore
      UIManager.CardSdkReactNativeView.Commands.generateToken,
      []
    );
  }, []);

  useImperativeHandle(
    ref,
    () => ({
      generateToken: () => {
        generateToken();
      },
    }),
    [generateToken]
  );

  const handleOnSuccess = ({
    nativeEvent: { data },
  }: NativeSyntheticEvent<{ data: Object }>) => {
    onSuccess(data);
  };

  const handleOnHeightChange = ({
    nativeEvent: { data },
  }: NativeSyntheticEvent<{ data: number }>) => {
    LayoutAnimation.spring();
    setHeight(data);
    onHeightChange(data);
  };

  const handleOnReady = () => {
    onReady();
    setAddFlex(true);
    setTimeout(() => {
      setAddFlex(false);
    }, 1);
  };

  const handleOnFocus = () => {
    onFocus();
  };

  const handleOnBinIdentification = ({
    nativeEvent: { data },
  }: NativeSyntheticEvent<{ data: Object }>) => {
    onBinIdentification(data);
  };
  const handleOnInvalidInput = ({
    nativeEvent: { data },
  }: NativeSyntheticEvent<{ data: boolean }>) => {
    onInvalidInput(data);
  };
  const handleOnError = ({
    nativeEvent: { data },
  }: NativeSyntheticEvent<{ data: object }>) => {
    onError(data);
  };

  const handleOnChangeSaveCard = ({
    nativeEvent: { data },
  }: NativeSyntheticEvent<{ data: boolean }>) => {
    onChangeSaveCard(data);
  };

  const handleOnCanceled = () => {
    onCanceled?.();
  };

  const handleOnScannerClick = () => {
    onScannerClick?.();
  };

  const handleOnThreeDSRedirect = ({
    nativeEvent: { data },
  }: NativeSyntheticEvent<{ data: string }>) => {
    onThreeDSRedirect?.(data);
  };

  const iosConfig = useMemo(() => {
    // if (config?.features?.alternativeCardInputs.cardNFC !== undefined) {
    //   return {
    //     ...config,
    //     features: {
    //       ...config.features,
    //       alternativeCardInputs: {
    //         ...(config.features.alternativeCardInputs ?? {
    //           cardNFC: false,
    //           cardScanner: false,
    //         }),
    //         cardNFC: false,
    //       },
    //     },
    //   };
    // } else {
    return { ...config };
    // }
  }, [config]);

  return (
    <View
      style={{
        ...style,
        height: height,
        flex: addFlex ? 0.1 : 0,
      }}
    >
      <CardSdkReactNativeView
        style={{ ...style, flex: 1, height: height }}
        config={iosConfig}
        ref={viewRef}
        onSuccess={handleOnSuccess}
        onReadyCallback={handleOnReady}
        onFocusCallback={handleOnFocus}
        onHeightChange={handleOnHeightChange}
        onBinIdentification={handleOnBinIdentification}
        onInvalidInput={handleOnInvalidInput}
        onChangeSaveCard={handleOnChangeSaveCard}
        onError={handleOnError}
        onCanceledCallback={handleOnCanceled}
        onScannerClickCallback={handleOnScannerClick}
        onThreeDSRedirect={handleOnThreeDSRedirect}
      />
    </View>
  );
}

export default forwardRef(TapCardView);
