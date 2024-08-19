import scipy.io
import pickle
import numpy as np

# Load the .mat file
mat_file = 'UAVEMA/trainDataLV.mat'
mat_data = scipy.io.loadmat(mat_file)

array_data = np.array(mat_data['trainDataLV'])

# Save the data to a .pkl file
pkl_file = 'UAVEMA/UAVEMA_train.pkl'
with open(pkl_file, 'wb') as f:
    pickle.dump(array_data,f)

mat_file = 'UAVEMA/testData.mat'
mat_data = scipy.io.loadmat(mat_file)

array_data = np.array(mat_data['testData'])

# Save the data to a .pkl file
pkl_file = 'UAVEMA/UAVEMA_test.pkl'
with open(pkl_file, 'wb') as f:
    pickle.dump(array_data, f)

mat_file = 'UAVEMA/testLabels.mat'
mat_data = scipy.io.loadmat(mat_file)

array_data = np.array(mat_data['testLabels'])

# Save the data to a .pkl file
pkl_file = 'UAVEMA/UAVEMA_test_label.pkl'
with open(pkl_file, 'wb') as f:
    pickle.dump(array_data, f)

print(f"Converted {mat_file} to {pkl_file}")

