package com.example.com.hpplay.hisi.test;

import android.Manifest;
import android.app.Activity;
import android.content.Context;
import android.content.pm.PackageManager;
import android.content.res.Resources;
import android.graphics.Color;
import android.media.MediaCodec;
import android.media.MediaFormat;
import android.os.Bundle;
import android.util.DisplayMetrics;
import android.util.Log;
import android.view.Surface;
import android.view.SurfaceHolder;
import android.view.SurfaceView;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.view.WindowManager;
import android.widget.Button;

import java.io.File;
import java.io.FileInputStream;
import java.io.InputStream;
import java.nio.ByteBuffer;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Logger;
import android.support.v4.content.ContextCompat;
import android.support.v4.app.ActivityCompat;

public class FullscreenActivity extends Activity {
    private String TAG = "FullscreenActivity";
    private Surface mSurface;
    private SurfaceView texture;
    private Button mButton;
    private MediaCodec mMC;
    private boolean mStop = false;
    private Context mContext;
    private ByteBuffer[] inputBuffers;
    private Thread mListenerThreadTest;
    private int feed_delay = 0;
    private long[] mFramePts = new long[3000];
    private long starttime = 0;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        Log.i(TAG, "weiweiwei");
        super.onCreate(savedInstanceState);
        requestWindowFeature(Window.FEATURE_NO_TITLE);
        requestWindowFeature(Window.FEATURE_INDETERMINATE_PROGRESS);
        getWindow().getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_HIDE_NAVIGATION);
        getWindow().setFlags(WindowManager.LayoutParams.FLAG_FULLSCREEN, WindowManager.LayoutParams.FLAG_FULLSCREEN);
        setContentView(R.layout.activity_fullscreen);
        texture = (SurfaceView) findViewById(R.id.textureView1);
        mButton = (Button) findViewById(R.id.dummy_button);
        mContext = this.getApplicationContext();
        Log.i(TAG, "weiweiwei");
        Log.i(TAG, "weiweiwei");
        texture.getHolder().addCallback(callback);
        texture.setBackgroundColor(Color.TRANSPARENT);
        mButton.setOnClickListener(mPlayListener);
        Log.i(TAG, "weiweiwei");
        WindowManager windowManager = getWindowManager();
        DisplayMetrics dm = new DisplayMetrics();
        windowManager.getDefaultDisplay().getMetrics(dm);
        int screenWidth = dm.widthPixels;
        int screenHeight = dm.heightPixels;
        ViewGroup.LayoutParams textureParameter = texture.getLayoutParams();
        textureParameter.width = screenWidth;
        textureParameter.height = (int)(screenWidth * 180 / 320.f);
        texture.setLayoutParams(textureParameter);
        checkPermission();

    }

    private void checkPermission() {
        List<String> permissionList = new ArrayList<>();
        if (ContextCompat.checkSelfPermission(this,
                Manifest.permission.WRITE_EXTERNAL_STORAGE) != PackageManager.PERMISSION_GRANTED) {
            permissionList.add(Manifest.permission.WRITE_EXTERNAL_STORAGE);
        }
        String[] permissionArr = new String[]{};
        if(permissionList.size() > 0){
            ActivityCompat.requestPermissions(this, permissionList.toArray(permissionArr),100);
            return;
        }
    }

    public void onRequestPermissionsResult(
            int requestCode, String[] permissions, int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        if (requestCode != 100) {
            Log.i(TAG, "onRequestPermissionsResult failed requestCode: " + requestCode);
            finish();
            return;
        }
        if (grantResults.length <= 0) {
            Log.i(TAG, "onRequestPermissionsResult grantResults.length: " + grantResults.length);
            finish();
            return;
        }
        if (grantResults[0] != PackageManager.PERMISSION_GRANTED) {
            Log.i(TAG, "onRequestPermissionsResult grantResults[0]: " + grantResults[0]);
            finish();
            return;
        }
    }

    @Override
    protected void onPause() {
        super.onPause();
        mStop = true;
    }


    private SurfaceHolder.Callback callback = new SurfaceHolder.Callback() {
        @Override
        public void surfaceDestroyed(SurfaceHolder holder) {
            Log.i(TAG, "SurfaceHolder Destroyed");
        }

        @Override
        public void surfaceCreated(SurfaceHolder holder) {
            Log.i(TAG, "SurfaceHolder Created");
            holder.setKeepScreenOn(true);
            mSurface = holder.getSurface();
        }

        @Override
        public void surfaceChanged(SurfaceHolder holder, int format, int width,
                                   int height) {
            Log.i(TAG, "video SurfaceHolder Size Changed to " + width + "x" + height);
        }
    };

    private View.OnClickListener mPlayListener = new View.OnClickListener() {
        @Override
        public void onClick(View v) {
            feed_delay = 30;
            mListenerThreadTest = new Thread() {
                public void run() {
                    try {
                        renderToSurface1();
                    } catch (Exception e) {
                        mStop = true;
                    }
                }
            };
            mListenerThreadTest.start();
        }
    };

    private void drawFrame() {
        Log.i(TAG, "started drawFrame...");
        int outputBufferIndex;
        MediaCodec.BufferInfo bufferInfo = new MediaCodec.BufferInfo();
        while (!mStop) {
            //try {
            outputBufferIndex = mMC.dequeueOutputBuffer(bufferInfo, 10000);
            Log.i(TAG, "iFrameLen outputBufferIndex " + outputBufferIndex);
            if (outputBufferIndex >= 0) {
                mMC.releaseOutputBuffer(outputBufferIndex, true);
            }
                /*
            }
            catch (IllegalStateException ise)
            {
                ise.printStackTrace();
                try {
                    Thread.sleep(16);
                } catch (InterruptedException e) {
                    e.printStackTrace();
                }
            }
            */
        }
        Log.i(TAG, "exited drawFrame...");
    }

    private void renderToSurface1() throws Exception {

        Log.i(TAG, "weiweiwei111");
        long rendertime = System.currentTimeMillis();
        int i = 0;
        int diff;
        int mSPSLen;
        int mPPSLen;
        int mCount = 0;
        boolean hasrender = false;
        int iFrameLen = 0;
        byte[] bFrameLen = new byte[4];
        byte[] mTest264 = new byte[2 * 1024 * 1024];
        Log.i(TAG, "weiweiwei111");
        Resources resources = mContext.getResources();//MiniApplication.getAppContext().getResources();
        InputStream is = resources.openRawResource(R.raw.out1080);

        /*File f= new File("/sdcard/stream.h264");
        if(!f.exists()){
            Log.i(TAG,"weiweiwei,要读取的文件不存在");
        }
        */
        Log.i(TAG, "weiweiwei222");
        //InputStream is = new FileInputStream(f);
        //FileInputStream is = new FileInputStream(f);
        Log.i(TAG, "weiweiwe333");
        is.read(bFrameLen, 0, 4);
        Log.i(TAG, "weiweiwe444");

        iFrameLen = (byte) bFrameLen[3] & 0xff;
        iFrameLen <<= 8;
        iFrameLen |= (byte) bFrameLen[2] & 0xff;
        iFrameLen <<= 8;
        iFrameLen |= bFrameLen[1] & 0xff;
        iFrameLen <<= 8;
        iFrameLen |= bFrameLen[0] & 0xff;
        Log.i(TAG, "weiweiwei555");
        Log.i(TAG, "iFrameLen=" + iFrameLen);

        int start = 0;
        int mOffset264 = 1;

        is.read(mTest264, 0, iFrameLen);
        Log.i(TAG, "weiweiwei111");
        for (start = mOffset264; start < iFrameLen - 4; start++) {
            if ((mTest264[start] == 0) && (mTest264[start + 1] == 0) && (mTest264[start + 2] == 0) && (mTest264[start + 3] == 1)) {
                break;
            }
        }
        Log.i(TAG, "weiweiwei111");
        mSPSLen = start;
        mPPSLen = iFrameLen - start;
        Log.i(TAG, "mSPSLen " + mSPSLen + " mPPSLen " + mPPSLen);
        //media codec instancemSPSLen
        mMC = MediaCodec.createDecoderByType("video/avc");
        //mMC = MediaCodec.createByCodecName("OMX.rk.video_decoder.avc");// .createCoderByName("video/avc");
        Log.i(TAG, "createDecoderByType");
        MediaFormat mediaFormat = new MediaFormat();
        mediaFormat.setString("mime", "video/avc");
        mediaFormat.setInteger("width", 1920);
        mediaFormat.setInteger("height", 1080);

        mediaFormat.setByteBuffer("csd-0", ByteBuffer.wrap(mTest264, 0, mSPSLen));
        mediaFormat.setByteBuffer("csd-1", ByteBuffer.wrap(mTest264, mSPSLen, mPPSLen));

        mMC.configure(mediaFormat, mSurface, null, 0);
        mMC.start();

        inputBuffers = mMC.getInputBuffers();

        int inputBufferIndex;
        long presentationTimeUs = 0;
        mStop = false;
        starttime = System.currentTimeMillis();
        while (!mStop) {
            iFrameLen = is.read(bFrameLen, 0, 4);
            if (iFrameLen < 0) {
                mStop = true;
                break;
            }
            iFrameLen = bFrameLen[3] & 0xff;
            iFrameLen <<= 8;
            iFrameLen |= bFrameLen[2] & 0xff;
            iFrameLen <<= 8;
            iFrameLen |= bFrameLen[1] & 0xff;
            iFrameLen <<= 8;
            iFrameLen |= bFrameLen[0] & 0xff;
            if (iFrameLen < 0) {
                mStop = true;
                break;
            }
            mOffset264 = is.read(mTest264, 0, iFrameLen);
            if (mOffset264 < 0) {
                mStop = true;
                break;
            }
            if (iFrameLen > mOffset264) {
                is.read(mTest264, mOffset264, iFrameLen - mOffset264);
            }

            inputBufferIndex = mMC.dequeueInputBuffer(5000000);
            if (inputBufferIndex >= 0) {
                inputBuffers[inputBufferIndex].clear();
                inputBuffers[inputBufferIndex].put(mTest264, 0, iFrameLen);
                rendertime = System.currentTimeMillis();
                diff = (int) (rendertime - starttime);
                presentationTimeUs = diff * 1000;
                mFramePts[mCount] = diff;
                mMC.queueInputBuffer(inputBufferIndex, 0, iFrameLen, 0, 0);
                mCount++;
                Log.i(TAG, "mCount " + mCount + "iFrameLen " + iFrameLen
                        + " inputBuffers[inputBufferIndex] " + inputBuffers[inputBufferIndex].capacity());
                if (feed_delay > 0) {
                    Thread.sleep(feed_delay);
                }
            } else {
                while (inputBufferIndex < 0) {
                    Thread.sleep(16);
                    inputBufferIndex = mMC.dequeueInputBuffer(5000000);
                }
                inputBuffers[inputBufferIndex].clear();
                inputBuffers[inputBufferIndex].put(mTest264, 0, iFrameLen);
                rendertime = System.currentTimeMillis();
                diff = (int) (rendertime - starttime);
                presentationTimeUs = diff * 1000;
                mFramePts[mCount] = diff;
                mMC.queueInputBuffer(inputBufferIndex, 0, iFrameLen, presentationTimeUs, 0);
                mCount++;
            }
            if (!hasrender) {
                hasrender = true;
                new Thread() {
                    public void run() {
                        drawFrame();
                    }
                }.start();
            }
        }
        mMC.stop();
        mMC.release();
        mMC = null;
    }
}


